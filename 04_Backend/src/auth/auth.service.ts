import {
  BadRequestException,
  ConflictException,
  HttpException,
  HttpStatus,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { createHash, randomBytes, randomInt, timingSafeEqual } from 'crypto';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcryptjs';
import { RedisService } from '../redis/redis.service';
import { AccountStatus } from './auth.enums';
import { LoginDto, RegisterDto, RequestEmailVerificationDto } from './auth.dto';
import { User } from './user.entity';
import { AuthTokens, AuthUser } from './auth.types';

@Injectable()
export class AuthService {
  private readonly otpTtl = 300;
  private readonly otpCooldown = 60;
  private readonly otpMaxAttempts = 5;
  private readonly verificationTtl = 900;
  private readonly refreshTtl = 60 * 60 * 24 * 30;

  constructor(
    @InjectRepository(User) private readonly users: Repository<User>,
    private readonly redis: RedisService,
    private readonly jwtService: JwtService,
    private readonly config: ConfigService,
  ) {}

  async register(input: RegisterDto, ip: string) {
    await this.enforceRateLimit(`register:ip:${ip}`, 10, 3600);
    const email = input.email.trim().toLowerCase();
    const phone = input.phone.trim();
    const existing = await this.users.findOne({
      where: [{ email }, { phone }],
    });
    if (existing)
      throw new ConflictException('Email or phone is already registered');

    const user = this.users.create({
      name: input.name.trim(),
      email,
      phone,
      passwordHash: await bcrypt.hash(input.password, 12),
      phoneVerified: false,
      emailVerified: false,
      accountStatus: AccountStatus.ACTIVE,
      role: 'USER' as User['role'],
    });
    const saved = await this.users.save(user);
    await this.issuePhoneOtp(saved.phone, ip);
    await this.issueEmailVerification(saved);
    return { user: this.toPublicUser(saved) };
  }

  async requestPhoneOtp(phone: string, ip: string) {
    await this.enforceRateLimit(`otp:ip:${ip}`, 10, 3600);
    const user = await this.users.findOne({ where: { phone } });
    if (!user || user.phoneVerified)
      return { message: 'If eligible, an OTP has been sent' };
    await this.issuePhoneOtp(phone, ip);
    return { message: 'If eligible, an OTP has been sent' };
  }

  async verifyPhone(phone: string, otp: string) {
    const user = await this.users.findOne({ where: { phone } });
    if (!user) throw new BadRequestException('Invalid verification request');
    const key = this.otpKey(phone);
    const attemptsKey = `${key}:attempts`;
    const attempts = Number((await this.redis.get(attemptsKey)) ?? 0);
    if (attempts >= this.otpMaxAttempts) {
      throw new HttpException(
        'OTP attempts exceeded',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    const stored = await this.redis.get(key);
    if (!stored || !this.matchesSecret(otp, stored)) {
      const nextAttempts = await this.redis.incr(attemptsKey);
      if (nextAttempts === 1) await this.redis.expire(attemptsKey, this.otpTtl);
      throw new BadRequestException('Invalid or expired OTP');
    }

    user.phoneVerified = true;
    await this.users.save(user);
    await this.redis.del(key);
    await this.redis.del(attemptsKey);
    return { user: this.toPublicUser(user) };
  }

  async requestEmailVerification(
    userId: string,
    input: RequestEmailVerificationDto,
  ) {
    const user = await this.users.findOne({ where: { id: userId } });
    if (!user) throw new UnauthorizedException('User not found');
    if (input.email && input.email.trim().toLowerCase() !== user.email) {
      throw new BadRequestException('Email does not match the account');
    }
    if (!user.emailVerified) await this.issueEmailVerification(user);
    return { message: 'If eligible, a verification email has been sent' };
  }

  async verifyEmail(token: string) {
    const tokenHash = this.hashSecret(token);
    const userId = await this.redis.get(this.emailTokenKey(tokenHash));
    if (!userId)
      throw new BadRequestException('Invalid or expired email token');
    const user = await this.users.findOne({ where: { id: userId } });
    if (!user) throw new BadRequestException('Invalid verification request');
    user.emailVerified = true;
    await this.users.save(user);
    await this.redis.del(this.emailTokenKey(tokenHash));
    return { user: this.toPublicUser(user) };
  }

  async login(
    input: LoginDto,
  ): Promise<AuthTokens & { user: ReturnType<AuthService['toPublicUser']> }> {
    const email = input.email.trim().toLowerCase();
    const user = await this.users
      .createQueryBuilder('user')
      .addSelect('user.passwordHash')
      .where('user.email = :email', { email })
      .getOne();
    if (!user || !(await bcrypt.compare(input.password, user.passwordHash))) {
      throw new UnauthorizedException('Invalid credentials');
    }
    this.assertActive(user);
    if (!user.phoneVerified || !user.emailVerified) {
      throw new UnauthorizedException(
        'Phone and email verification are required',
      );
    }
    const tokens = await this.issueTokens(user);
    return { ...tokens, user: this.toPublicUser(user) };
  }

  async refresh(refreshToken: string): Promise<AuthTokens> {
    const tokenHash = this.hashSecret(refreshToken);
    const key = `auth:refresh:${tokenHash}`;
    const userId = await this.redis.get(key);
    if (!userId)
      throw new UnauthorizedException('Invalid or expired refresh token');
    await this.redis.del(key);
    const user = await this.users.findOne({ where: { id: userId } });
    if (!user) throw new UnauthorizedException('Invalid refresh session');
    this.assertActive(user);
    return this.issueTokens(user);
  }

  async logout(refreshToken: string) {
    await this.redis.del(`auth:refresh:${this.hashSecret(refreshToken)}`);
    return { message: 'Logged out' };
  }

  async getCurrentUser(userId: string) {
    const user = await this.users.findOne({ where: { id: userId } });
    if (!user) throw new UnauthorizedException('User not found');
    this.assertActive(user);
    return this.toPublicUser(user);
  }

  private async issuePhoneOtp(phone: string, ip: string) {
    const cooldownKey = `${this.otpKey(phone)}:cooldown`;
    if (await this.redis.get(cooldownKey)) {
      throw new HttpException(
        'Please wait before requesting another OTP',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    const otp =
      this.developmentOverride('AUTH_DEV_OTP') ??
      String(randomInt(100000, 1000000));
    const key = this.otpKey(phone);
    await this.redis.set(key, this.hashSecret(otp), this.otpTtl);
    await this.redis.set(`${key}:cooldown`, '1', this.otpCooldown);
    await this.redis.del(`${key}:attempts`);
    void ip;
  }

  private async issueEmailVerification(user: User) {
    const token =
      this.developmentOverride('AUTH_DEV_EMAIL_TOKEN') ??
      randomBytes(32).toString('hex');
    await this.redis.set(
      this.emailTokenKey(this.hashSecret(token)),
      user.id,
      this.verificationTtl,
    );
  }

  private async issueTokens(user: User): Promise<AuthTokens> {
    const jti = randomBytes(16).toString('hex');
    const payload: AuthUser = {
      sub: user.id,
      role: user.role,
      accountStatus: user.accountStatus,
      jti,
    };
    const accessToken = await this.jwtService.signAsync(payload, {
      expiresIn: this.config.get<string>('ACCESS_TOKEN_TTL', '15m') as never,
    });
    const refreshToken = randomBytes(48).toString('base64url');
    await this.redis.set(
      `auth:refresh:${this.hashSecret(refreshToken)}`,
      user.id,
      this.refreshTtl,
    );
    return { accessToken, refreshToken };
  }

  private async enforceRateLimit(key: string, limit: number, ttl: number) {
    const count = await this.redis.incr(key);
    if (count === 1) await this.redis.expire(key, ttl);
    if (count > limit) {
      throw new HttpException(
        'Too many requests',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
  }

  private assertActive(user: User) {
    if (user.accountStatus !== AccountStatus.ACTIVE) {
      throw new UnauthorizedException('Account is not active');
    }
  }

  private toPublicUser(user: User) {
    return {
      id: user.id,
      name: user.name,
      phone: user.phone,
      email: user.email,
      phoneVerified: user.phoneVerified,
      emailVerified: user.emailVerified,
      accountStatus: user.accountStatus,
      role: user.role,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    };
  }

  private otpKey(phone: string) {
    return `auth:otp:${this.hashSecret(phone)}`;
  }

  private emailTokenKey(tokenHash: string) {
    return `auth:email:${tokenHash}`;
  }

  private hashSecret(value: string) {
    return createHash('sha256').update(value).digest('hex');
  }

  private matchesSecret(value: string, expectedHash: string) {
    const actual = Buffer.from(this.hashSecret(value));
    const expected = Buffer.from(expectedHash);
    return (
      actual.length === expected.length && timingSafeEqual(actual, expected)
    );
  }

  private developmentOverride(name: string) {
    if (this.config.get('NODE_ENV', 'development') !== 'development')
      return undefined;
    return this.config.get<string>(name) || undefined;
  }
}
