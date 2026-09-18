import { Body, Controller, Get, Patch, Req, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { FastifyRequest } from 'fastify';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser } from '../auth/auth.types';
import { UpdateProfileDto } from './profile.dto';
import { ProfileService } from './profile.service';

@ApiTags('profile')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('profile')
export class ProfileController {
  constructor(private readonly profiles: ProfileService) {}

  @Get()
  @ApiOperation({ summary: 'Get the current user profile' })
  @ApiResponse({ status: 200, description: 'Safe profile information' })
  getCurrent(@Req() request: FastifyRequest & { user: AuthUser }) {
    return this.profiles.getCurrent(request.user.sub);
  }

  @Patch()
  @ApiOperation({ summary: 'Update the current user profile' })
  updateCurrent(
    @Req() request: FastifyRequest & { user: AuthUser },
    @Body() input: UpdateProfileDto,
  ) {
    return this.profiles.updateCurrent(request.user.sub, input);
  }
}
