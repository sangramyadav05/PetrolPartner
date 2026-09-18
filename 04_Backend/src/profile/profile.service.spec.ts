import { NotFoundException } from '@nestjs/common';
import { ProfileService } from './profile.service';

const profile = {
  id: 'profile-1',
  userId: 'user-1',
  profileImage: null,
  rating: '0.00',
  completedRides: 0,
  createdAt: new Date(),
  updatedAt: new Date(),
};

describe('ProfileService', () => {
  it('creates and updates only the current user profile', async () => {
    const profiles = {
      findOne: jest
        .fn()
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(profile),
      create: jest.fn((value) => ({ ...profile, ...value })),
      save: jest.fn(async (value) => value),
    };
    const users = { findOne: jest.fn().mockResolvedValue({ id: 'user-1' }) };
    const service = new ProfileService(profiles as never, users as never);

    const created = await service.getCurrent('user-1');
    const updated = await service.updateCurrent('user-1', {
      profileImage: 'https://example.com/profile.jpg',
    });

    expect(created.userId).toBe('user-1');
    expect(updated.profileImage).toBe('https://example.com/profile.jpg');
    expect(
      profiles.findOne.mock.calls.every(
        ([query]) => query.where.userId === 'user-1',
      ),
    ).toBe(true);
  });

  it('rejects a missing user profile owner', async () => {
    const profiles = { findOne: jest.fn().mockResolvedValue(null) };
    const users = { findOne: jest.fn().mockResolvedValue(null) };
    const service = new ProfileService(profiles as never, users as never);

    await expect(service.getCurrent('unknown')).rejects.toThrow(
      NotFoundException,
    );
  });
});
