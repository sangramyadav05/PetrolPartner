import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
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
import { AuthUser } from '../auth/auth.types';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CreateVehicleDto, UpdateVehicleDto } from './vehicle.dto';
import { VehicleService } from './vehicle.service';

@ApiTags('vehicles')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('vehicles')
export class VehicleController {
  constructor(private readonly vehicles: VehicleService) {}

  @Post()
  @ApiOperation({ summary: 'Register a vehicle for the current user' })
  @ApiResponse({ status: 201, description: 'Vehicle registered' })
  create(
    @Req() request: FastifyRequest & { user: AuthUser },
    @Body() input: CreateVehicleDto,
  ) {
    return this.vehicles.create(request.user.sub, input);
  }

  @Get()
  @ApiOperation({ summary: 'List the current user vehicles' })
  list(@Req() request: FastifyRequest & { user: AuthUser }) {
    return this.vehicles.list(request.user.sub);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get one vehicle owned by the current user' })
  get(
    @Req() request: FastifyRequest & { user: AuthUser },
    @Param('id') id: string,
  ) {
    return this.vehicles.get(request.user.sub, id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update one vehicle owned by the current user' })
  update(
    @Req() request: FastifyRequest & { user: AuthUser },
    @Param('id') id: string,
    @Body() input: UpdateVehicleDto,
  ) {
    return this.vehicles.update(request.user.sub, id, input);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Deactivate one vehicle owned by the current user' })
  deactivate(
    @Req() request: FastifyRequest & { user: AuthUser },
    @Param('id') id: string,
  ) {
    return this.vehicles.deactivate(request.user.sub, id);
  }
}
