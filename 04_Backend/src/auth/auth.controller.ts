import {
  Body,
  Controller,
  Get,
  Ip,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { FastifyRequest } from 'fastify';
import { AuthService } from './auth.service';
import {
  LoginDto,
  LogoutDto,
  RefreshTokenDto,
  RegisterDto,
  RequestEmailVerificationDto,
  RequestPhoneOtpDto,
  VerifyEmailDto,
  VerifyPhoneDto,
} from './auth.dto';
import { JwtAuthGuard } from './jwt-auth.guard';
import { AuthUser } from './auth.types';

@ApiTags('auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('register')
  @ApiOperation({ summary: 'Register a user account' })
  @ApiResponse({
    status: 201,
    description: 'Account created without sensitive fields',
  })
  register(@Body() input: RegisterDto, @Ip() ip: string) {
    return this.authService.register(input, ip);
  }

  @Post('phone/request')
  @ApiOperation({ summary: 'Request a phone verification OTP' })
  requestPhoneOtp(@Body() input: RequestPhoneOtpDto, @Ip() ip: string) {
    return this.authService.requestPhoneOtp(input.phone, ip);
  }

  @Post('phone/verify')
  @ApiOperation({ summary: 'Verify a phone OTP' })
  verifyPhone(@Body() input: VerifyPhoneDto) {
    return this.authService.verifyPhone(input.phone, input.otp);
  }

  @Post('email/request')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Request email verification' })
  requestEmailVerification(
    @Req() request: FastifyRequest & { user: AuthUser },
    @Body() input: RequestEmailVerificationDto,
  ) {
    return this.authService.requestEmailVerification(request.user.sub, input);
  }

  @Post('email/verify')
  @ApiOperation({ summary: 'Verify an email token' })
  verifyEmail(@Body() input: VerifyEmailDto) {
    return this.authService.verifyEmail(input.token);
  }

  @Post('login')
  @ApiOperation({ summary: 'Login with verified email and password' })
  login(@Body() input: LoginDto) {
    return this.authService.login(input);
  }

  @Post('refresh')
  @ApiOperation({ summary: 'Rotate a refresh token' })
  refresh(@Body() input: RefreshTokenDto) {
    return this.authService.refresh(input.refreshToken);
  }

  @Post('logout')
  @ApiOperation({ summary: 'Invalidate a refresh token' })
  logout(@Body() input: LogoutDto) {
    return this.authService.logout(input.refreshToken);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get the current authenticated user' })
  me(@Req() request: FastifyRequest & { user: AuthUser }) {
    return this.authService.getCurrentUser(request.user.sub);
  }
}
