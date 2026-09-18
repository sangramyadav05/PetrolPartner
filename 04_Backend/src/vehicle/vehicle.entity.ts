import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';
import { User } from '../auth/user.entity';
import { VehicleType, VehicleVerificationStatus } from './vehicle.enums';

@Entity('vehicles')
@Index(['registrationNumber'], { unique: true })
@Index(['userId'])
export class Vehicle {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'user_id', type: 'uuid' })
  userId: string;

  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;

  @Column({ name: 'vehicle_type', type: 'enum', enum: VehicleType })
  vehicleType: VehicleType;

  @Column({ length: 80 })
  make: string;

  @Column({ length: 80 })
  model: string;

  @Column({ name: 'registration_number', length: 32 })
  registrationNumber: string;

  @Column({ type: 'numeric', precision: 6, scale: 2 })
  mileage: string;

  @Column({
    name: 'verification_status',
    type: 'enum',
    enum: VehicleVerificationStatus,
    default: VehicleVerificationStatus.PENDING,
  })
  verificationStatus: VehicleVerificationStatus;

  @Column({ name: 'is_active', default: true })
  isActive: boolean;

  @CreateDateColumn({ name: 'created_at', type: 'timestamptz' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at', type: 'timestamptz' })
  updatedAt: Date;
}
