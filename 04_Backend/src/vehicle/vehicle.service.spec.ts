import { NotFoundException } from '@nestjs/common';
import { VehicleService } from './vehicle.service';
import { VehicleType, VehicleVerificationStatus } from './vehicle.enums';

const vehicle = {
  id: 'vehicle-1',
  userId: 'user-1',
  vehicleType: VehicleType.CAR,
  make: 'Toyota',
  model: 'Corolla',
  registrationNumber: 'MH12AB1234',
  mileage: '18.50',
  verificationStatus: VehicleVerificationStatus.PENDING,
  isActive: true,
  createdAt: new Date(),
  updatedAt: new Date(),
};

describe('VehicleService', () => {
  it('creates and lists only vehicles owned by the current user', async () => {
    const vehicles = {
      create: jest.fn((value) => ({ ...vehicle, ...value })),
      save: jest.fn(async (value) => value),
      find: jest.fn().mockResolvedValue([vehicle]),
    };
    const service = new VehicleService(vehicles as never);

    const created = await service.create('user-1', {
      vehicleType: VehicleType.CAR,
      make: 'Toyota',
      model: 'Corolla',
      registrationNumber: 'mh12ab1234',
      mileage: 18.5,
    });
    const listed = await service.list('user-1');

    expect(created.registrationNumber).toBe('MH12AB1234');
    expect(created.mileage).toBe(18.5);
    expect(listed).toHaveLength(1);
    expect(vehicles.find.mock.calls[0][0].where.userId).toBe('user-1');
  });

  it('rejects access, update, and deletion for another user vehicle', async () => {
    const vehicles = {
      findOne: jest.fn().mockResolvedValue(null),
    };
    const service = new VehicleService(vehicles as never);

    await expect(service.get('user-2', 'vehicle-1')).rejects.toThrow(
      NotFoundException,
    );
    await expect(
      service.update('user-2', 'vehicle-1', { make: 'Other' }),
    ).rejects.toThrow(NotFoundException);
    await expect(service.deactivate('user-2', 'vehicle-1')).rejects.toThrow(
      NotFoundException,
    );

    expect(
      vehicles.findOne.mock.calls.every(
        ([query]) => query.where.userId === 'user-2',
      ),
    ).toBe(true);
  });

  it('deactivates an owned vehicle without deleting its record', async () => {
    const vehicles = {
      findOne: jest.fn().mockResolvedValue({ ...vehicle }),
      save: jest.fn(async (value) => value),
    };
    const service = new VehicleService(vehicles as never);

    const result = await service.deactivate('user-1', 'vehicle-1');

    expect(result.isActive).toBe(false);
    expect(vehicles.save).toHaveBeenCalled();
  });
});
