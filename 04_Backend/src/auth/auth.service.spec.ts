import {
  BadRequestException,
  HttpException,
  UnauthorizedException,
} from '@nestjs/common';
import * as bcrypt from 'bcryptjs';
import { AuthService } from './auth.service';
import { AccountStatus, UserRole } from './auth.enums';
import { User } from './user.entity';

class RedisFake {
  values = new Map<string, string>();
  async get(key: string) {
    return this.values.get(key) ?? null;
  }
  async set(key: string, value: string) {
    this.values.set(key, value);
    return 'OK';
  }
  async del(key: string) {
    this.values.delete(key);
    return 1;
  }
  async incr(key: string) {
    const value = Number(this.values.get(key) ?? 0) + 1;
    this.values.set(key, String(value));
    return value;
  }
  async expire() {
    return 1;
  }
}

const user = (overrides: Partial<User> = {}): User => ({
  id: 'user-1',
  name: 'Aarav Sharma',
  phone: '+919876543210',
  email: 'aarav@example.com',
  passwordHash: '',
  phoneVerified: false,
  emailVerified: false,
  accountStatus: AccountStatus.ACTIVE,
  role: UserRole.USER,
  createdAt: new Date(),
  updatedAt: new Date(),
  ...overrides,
});

describe('AuthService', () => {
  let service: AuthService;
  let redis: RedisFake;
  let savedUser: User;
  const repository = {
    findOne: jest.fn(),
    create: jest.fn((input) => input),
    save: jest.fn(async (value) => {
      savedUser = {
        ...value,
        id: value.id ?? 'user-1',
        createdAt: new Date(),
        updatedAt: new Date(),
      };
      return savedUser;
    }),
    createQueryBuilder: jest.fn(),
  };
  const jwt = { signAsync: jest.fn(async () => 'access-token') };
  const config = {
    get: jest.fn(
      (name: string, fallback?: string) =>
        ({
          NODE_ENV: 'development',
          AUTH_DEV_OTP: '123456',
          AUTH_DEV_EMAIL_TOKEN: 'email-token',
        })[name] ?? fallback,
    ),
  };

  beforeEach(() => {
    jest.clearAllMocks();
    redis = new RedisFake();
    savedUser = user();
    repository.findOne.mockResolvedValue(null);
    repository.createQueryBuilder.mockReturnValue({
      addSelect: () => ({
        where: () => ({ getOne: async () => savedUser }),
      }),
    });
    service = new AuthService(
      repository as never,
      redis as never,
      jwt as never,
      config as never,
    );
  });

  it('registers a user with a password hash and no sensitive response fields', async () => {
    const result = await service.register(
      {
        name: 'Aarav Sharma',
        phone: '+919876543210',
        email: 'AARAV@example.com',
        password: 'StrongPass123!',
      },
      '127.0.0.1',
    );

    expect(savedUser.passwordHash).not.toBe('StrongPass123!');
    expect(await bcrypt.compare('StrongPass123!', savedUser.passwordHash)).toBe(
      true,
    );
    expect(result.user).not.toHaveProperty('passwordHash');
    expect(redis.values.size).toBeGreaterThan(0);
  });

  it('rejects duplicate email or phone registration', async () => {
    repository.findOne.mockResolvedValue(user());

    await expect(
      service.register(
        {
          name: 'Another User',
          phone: '+919876543211',
          email: 'aarav@example.com',
          password: 'StrongPass123!',
        },
        '127.0.0.1',
      ),
    ).rejects.toThrow('already registered');
  });

  it('verifies an OTP once and rejects a reused or invalid OTP', async () => {
    repository.findOne.mockResolvedValue(user());
    await service.requestPhoneOtp('+919876543210', '127.0.0.1');

    const verified = await service.verifyPhone('+919876543210', '123456');
    expect(verified.user.phoneVerified).toBe(true);
    await expect(
      service.verifyPhone('+919876543210', '123456'),
    ).rejects.toThrow(BadRequestException);
  });

  it('limits invalid OTP attempts', async () => {
    repository.findOne.mockResolvedValue(user());
    await service.requestPhoneOtp('+919876543210', '127.0.0.1');

    for (let attempt = 0; attempt < 5; attempt++) {
      await expect(
        service.verifyPhone('+919876543210', '000000'),
      ).rejects.toThrow(BadRequestException);
    }
    await expect(
      service.verifyPhone('+919876543210', '000000'),
    ).rejects.toThrow(HttpException);
  });

  it('verifies an email token once', async () => {
    repository.findOne.mockResolvedValue(user());
    await service.requestEmailVerification('user-1', {});
    const result = await service.verifyEmail('email-token');
    expect(result.user.emailVerified).toBe(true);
    await expect(service.verifyEmail('email-token')).rejects.toThrow(
      BadRequestException,
    );
  });

  it('authenticates, rotates refresh tokens, and invalidates logout', async () => {
    const verified = user({
      phoneVerified: true,
      emailVerified: true,
      passwordHash: await bcrypt.hash('StrongPass123!', 4),
    });
    savedUser = verified;
    repository.createQueryBuilder.mockReturnValue({
      addSelect: () => ({ where: () => ({ getOne: async () => verified }) }),
    });
    repository.findOne.mockResolvedValue(verified);

    const tokens = await service.login({
      email: verified.email,
      password: 'StrongPass123!',
    });
    expect(tokens.accessToken).toBe('access-token');
    expect(tokens.refreshToken).toBeTruthy();

    const rotated = await service.refresh(tokens.refreshToken);
    expect(rotated.refreshToken).not.toBe(tokens.refreshToken);
    await expect(service.refresh(tokens.refreshToken)).rejects.toThrow(
      UnauthorizedException,
    );

    await service.logout(rotated.refreshToken);
    await expect(service.refresh(rotated.refreshToken)).rejects.toThrow(
      UnauthorizedException,
    );
  });
});
