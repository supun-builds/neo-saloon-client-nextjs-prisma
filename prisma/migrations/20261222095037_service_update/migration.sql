/*
  Warnings:

  - Changed the type of `type` on the `Media` table. No cast exists, the column would be dropped and recreated, which cannot be done if there is data, since the column is required.

*/
-- DropForeignKey
ALTER TABLE "Media" DROP CONSTRAINT "Media_serviceId_fkey";

-- DropForeignKey
ALTER TABLE "Media" DROP CONSTRAINT "Media_variantId_fkey";

-- AlterTable
ALTER TABLE "Media" ADD COLUMN     "index" INTEGER NOT NULL DEFAULT 0;

ALTER TABLE "Media"
ALTER COLUMN "type" TYPE "MediaType"
USING (
  CASE UPPER("type")
    WHEN 'IMAGE' THEN 'IMAGE'::"MediaType"
    WHEN 'VIDEO' THEN 'VIDEO'::"MediaType"
    WHEN 'PDF' THEN 'PDF'::"MediaType"
    ELSE 'IMAGE'::"MediaType"
  END
);

-- CreateTable
CREATE TABLE "ServiceMediaRecord" (
    "id" TEXT NOT NULL,
    "serviceId" TEXT NOT NULL,
    "mediaId" TEXT NOT NULL,
    "index" INTEGER NOT NULL,

    CONSTRAINT "ServiceMediaRecord_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "VariantMediaRecord" (
    "id" TEXT NOT NULL,
    "variantId" TEXT NOT NULL,
    "mediaId" TEXT NOT NULL,
    "index" INTEGER NOT NULL,

    CONSTRAINT "VariantMediaRecord_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "ServiceMediaRecord" ADD CONSTRAINT "ServiceMediaRecord_serviceId_fkey" FOREIGN KEY ("serviceId") REFERENCES "Service"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ServiceMediaRecord" ADD CONSTRAINT "ServiceMediaRecord_mediaId_fkey" FOREIGN KEY ("mediaId") REFERENCES "Media"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "VariantMediaRecord" ADD CONSTRAINT "VariantMediaRecord_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES "Variant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "VariantMediaRecord" ADD CONSTRAINT "VariantMediaRecord_mediaId_fkey" FOREIGN KEY ("mediaId") REFERENCES "Media"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
