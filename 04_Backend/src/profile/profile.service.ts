import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../auth/user.entity';
import { UpdateProfileDto } from './profile.dto';
import { Profile } from './profile.entity';

@Injectable()
export class ProfileService {
  constructor(
    @InjectRepository(Profile) private readonly profiles: Repository<Profile>,
    @InjectRepository(User) private readonly users: Repository<User>,
  ) {}

  async getCurrent(userId: string) {
    const profile = await this.ensureProfile(userId);
    return this.toResponse(profile, await this.getUser(userId));
  }

  async updateCurrent(userId: string, input: UpdateProfileDto) {
    const profile = await this.ensureProfile(userId);
    if (input.profileImage !== undefined)
      profile.profileImage = input.profileImage;
    const saved = await this.profiles.save(profile);
    return this.toResponse(saved, await this.getUser(userId));
  }

  private async ensureProfile(userId: string) {
    let profile = await this.profiles.findOne({ where: { userId } });
    if (!profile) {
      const user = await this.users.findOne({ where: { id: userId } });
      if (!user) throw new NotFoundException('User not found');
      profile = this.profiles.create({ userId, profileImage: null });
      profile = await this.profiles.save(profile);
    }
    return profile;
  }

  private async getUser(userId: string) {
    const user = await this.users.findOne({ where: { id: userId } });
    if (!user) throw new NotFoundException('User not found');
    return user;
  }

  private toResponse(profile: Profile, user: User) {
    return {
      id: profile.id,
      userId: profile.userId,
      name: user.name,
      phone: user.phone,
      email: user.email,
      phoneVerified: user.phoneVerified,
      emailVerified: user.emailVerified,
      accountStatus: user.accountStatus,
      role: user.role,
      profileImage: profile.profileImage,
      rating: Number(profile.rating),
      completedRides: profile.completedRides,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    };
  }
}
