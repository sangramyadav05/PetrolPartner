import { MigrationInterface, QueryRunner } from 'typeorm';

export class CreateProfilesAndVehicles1710000002000 implements MigrationInterface {
  name = 'CreateProfilesAndVehicles1710000002000';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `CREATE TYPE "public"."vehicles_vehicle_type_enum" AS ENUM('CAR', 'BIKE')`,
    );
    await queryRunner.query(
      `CREATE TYPE "public"."vehicles_verification_status_enum" AS ENUM('PENDING', 'VERIFIED', 'REJECTED')`,
    );
    await queryRunner.query(`
      CREATE TABLE "profiles" (
        "id" uuid NOT NULL DEFAULT uuid_generate_v4(),
        "user_id" uuid NOT NULL,
        "profile_image" character varying(500),
        "rating" numeric(3,2) NOT NULL DEFAULT 0,
        "completed_rides" integer NOT NULL DEFAULT 0,
        "created_at" TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
        "updated_at" TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
        CONSTRAINT "PK_profiles_id" PRIMARY KEY ("id"),
        CONSTRAINT "UQ_profiles_user_id" UNIQUE ("user_id"),
        CONSTRAINT "FK_profiles_user_id" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE,
        CONSTRAINT "CHK_profiles_rating" CHECK ("rating" >= 0 AND "rating" <= 5),
        CONSTRAINT "CHK_profiles_completed_rides" CHECK ("completed_rides" >= 0)
      )
    `);
    await queryRunner.query(`
      CREATE TABLE "vehicles" (
        "id" uuid NOT NULL DEFAULT uuid_generate_v4(),
        "user_id" uuid NOT NULL,
        "vehicle_type" "public"."vehicles_vehicle_type_enum" NOT NULL,
        "make" character varying(80) NOT NULL,
        "model" character varying(80) NOT NULL,
        "registration_number" character varying(32) NOT NULL,
        "mileage" numeric(6,2) NOT NULL,
        "verification_status" "public"."vehicles_verification_status_enum" NOT NULL DEFAULT 'PENDING',
        "is_active" boolean NOT NULL DEFAULT true,
        "created_at" TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
        "updated_at" TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
        CONSTRAINT "PK_vehicles_id" PRIMARY KEY ("id"),
        CONSTRAINT "FK_vehicles_user_id" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE,
        CONSTRAINT "UQ_vehicles_registration_number" UNIQUE ("registration_number"),
        CONSTRAINT "CHK_vehicles_mileage" CHECK ("mileage" > 0)
      )
    `);
    await queryRunner.query(
      `CREATE INDEX "IDX_vehicles_user_id" ON "vehicles" ("user_id")`,
    );
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`DROP INDEX "public"."IDX_vehicles_user_id"`);
    await queryRunner.query(`DROP TABLE "vehicles"`);
    await queryRunner.query(`DROP TABLE "profiles"`);
    await queryRunner.query(
      `DROP TYPE "public"."vehicles_verification_status_enum"`,
    );
    await queryRunner.query(`DROP TYPE "public"."vehicles_vehicle_type_enum"`);
  }
}
