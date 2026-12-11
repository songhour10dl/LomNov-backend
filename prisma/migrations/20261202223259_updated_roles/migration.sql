
BEGIN;

CREATE TYPE "Role_new" AS ENUM ('USER', 'LESSOR', 'ADMIN');

-- Remove existing defaults
ALTER TABLE "User"
  ALTER COLUMN "role" DROP DEFAULT;

ALTER TABLE "Lessor"
  ALTER COLUMN "role" DROP DEFAULT;

-- Map old roles to new roles
ALTER TABLE "User"
  ALTER COLUMN "role" TYPE "Role_new"
  USING (
    CASE
      WHEN "role"::text = 'RENTER' THEN 'USER'
      WHEN "role"::text = 'LANDLORD' THEN 'LESSOR'
      ELSE "role"::text
    END
  )::"Role_new";

ALTER TABLE "Lessor"
  ALTER COLUMN "role" TYPE "Role_new"
  USING (
    CASE
      WHEN "role"::text = 'RENTER' THEN 'USER'
      WHEN "role"::text = 'LANDLORD' THEN 'LESSOR'
      ELSE "role"::text
    END
  )::"Role_new";

-- Replace old enum
ALTER TYPE "Role" RENAME TO "Role_old";
ALTER TYPE "Role_new" RENAME TO "Role";

DROP TYPE "Role_old";

-- Restore defaults
ALTER TABLE "User"
  ALTER COLUMN "role" SET DEFAULT 'USER';

ALTER TABLE "Lessor"
  ALTER COLUMN "role" SET DEFAULT 'LESSOR';

COMMIT;
