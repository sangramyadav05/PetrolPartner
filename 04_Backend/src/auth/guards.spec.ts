import {
  ExecutionContext,
  ForbiddenException,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtAuthGuard } from './jwt-auth.guard';
import { RolesGuard } from './roles.guard';
import { AccountStatus, UserRole } from './auth.enums';

const context = (
  request: Record<string, unknown>,
  roles?: UserRole[],
): ExecutionContext =>
  ({
    switchToHttp: () => ({ getRequest: () => request }),
    getHandler: () => roles,
    getClass: () => undefined,
  }) as never;

describe('authentication guards', () => {
  it('accepts a valid bearer access token and rejects missing tokens', () => {
    const jwt = {
      verify: jest.fn(() => ({ sub: 'user-1', role: UserRole.USER })),
    };
    const guard = new JwtAuthGuard(jwt as never);
    const request: Record<string, unknown> = {
      headers: { authorization: 'Bearer token' },
    };

    expect(guard.canActivate(context(request))).toBe(true);
    expect(request.user).toEqual({ sub: 'user-1', role: UserRole.USER });
    expect(() => guard.canActivate(context({ headers: {} }))).toThrow(
      UnauthorizedException,
    );
  });

  it('enforces declared roles', () => {
    const guard = new RolesGuard({
      getAllAndOverride: jest.fn((_key, contexts) => contexts[0]),
    } as never);
    const request = {
      user: {
        sub: 'user-1',
        role: UserRole.USER,
        accountStatus: AccountStatus.ACTIVE,
      },
    };

    expect(guard.canActivate(context(request, [UserRole.USER]))).toBe(true);
    expect(() => guard.canActivate(context(request, [UserRole.ADMIN]))).toThrow(
      ForbiddenException,
    );
  });
});
