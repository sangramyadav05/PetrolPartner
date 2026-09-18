import { AccountStatus, UserRole } from './auth.enums';

export interface AuthUser {
  sub: string;
  role: UserRole;
  accountStatus: AccountStatus;
  jti: string;
}

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}
