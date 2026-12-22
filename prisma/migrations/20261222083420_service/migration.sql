/*
  Warnings:

  - You are about to drop the column `priorConsultation` on the `Service` table. All the data in the column will be lost.
  - You are about to drop the column `priorConsultation` on the `Variant` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "Service" DROP COLUMN "priorConsultation",
ADD COLUMN     "priorConsultationRequired" BOOLEAN NOT NULL DEFAULT false;

-- AlterTable
ALTER TABLE "Variant" DROP COLUMN "priorConsultation",
ADD COLUMN     "priorConsultationRequired" BOOLEAN NOT NULL DEFAULT false;
