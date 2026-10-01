ALTER TABLE
    "packages"
ADD
    COLUMN "logo_pk" INTEGER;

ALTER TABLE
    "packages"
ADD
    CONSTRAINT "package_logo_pk_fkey" FOREIGN KEY ("logo_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

ALTER TABLE
    "packages"
ADD
    COLUMN "backdrop_pk" INTEGER;

ALTER TABLE
    "packages"
ADD
    CONSTRAINT "package_backdrop_pk_fkey" FOREIGN KEY ("backdrop_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;
