import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreateVehicleDto, UpdateVehicleDto } from './vehicle.dto';
import { Vehicle } from './vehicle.entity';

@Injectable()
export class VehicleService {
  constructor(
    @InjectRepository(Vehicle) private readonly vehicles: Repository<Vehicle>,
  ) {}

  async create(userId: string, input: CreateVehicleDto) {
    const vehicle = this.vehicles.create({
      userId,
      vehicleType: input.vehicleType,
      make: input.make.trim(),
      model: input.model.trim(),
      registrationNumber: input.registrationNumber.trim().toUpperCase(),
      mileage: input.mileage.toFixed(2),
      isActive: true,
    });
    return this.toResponse(await this.vehicles.save(vehicle));
  }

  async list(userId: string) {
    const vehicles = await this.vehicles.find({
      where: { userId },
      order: { createdAt: 'DESC' },
    });
    return vehicles.map((vehicle) => this.toResponse(vehicle));
  }

  async get(userId: string, vehicleId: string) {
    return this.toResponse(await this.findOwned(userId, vehicleId));
  }

  async update(userId: string, vehicleId: string, input: UpdateVehicleDto) {
    const vehicle = await this.findOwned(userId, vehicleId);
    Object.assign(vehicle, {
      ...(input.vehicleType !== undefined && {
        vehicleType: input.vehicleType,
      }),
      ...(input.make !== undefined && { make: input.make.trim() }),
      ...(input.model !== undefined && { model: input.model.trim() }),
      ...(input.mileage !== undefined && { mileage: input.mileage.toFixed(2) }),
      ...(input.isActive !== undefined && { isActive: input.isActive }),
    });
    return this.toResponse(await this.vehicles.save(vehicle));
  }

  async deactivate(userId: string, vehicleId: string) {
    const vehicle = await this.findOwned(userId, vehicleId);
    vehicle.isActive = false;
    return this.toResponse(await this.vehicles.save(vehicle));
  }

  private async findOwned(userId: string, vehicleId: string) {
    const vehicle = await this.vehicles.findOne({
      where: { id: vehicleId, userId },
    });
    if (!vehicle) throw new NotFoundException('Vehicle not found');
    return vehicle;
  }

  private toResponse(vehicle: Vehicle) {
    return {
      id: vehicle.id,
      userId: vehicle.userId,
      vehicleType: vehicle.vehicleType,
      make: vehicle.make,
      model: vehicle.model,
      registrationNumber: vehicle.registrationNumber,
      mileage: Number(vehicle.mileage),
      verificationStatus: vehicle.verificationStatus,
      isActive: vehicle.isActive,
      createdAt: vehicle.createdAt,
      updatedAt: vehicle.updatedAt,
    };
  }
}
