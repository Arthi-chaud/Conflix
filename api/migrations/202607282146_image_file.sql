ALTER TABLE
    "images"
ADD
    COLUMN "file_pk" INTEGER;

ALTER TABLE
    "images"
ADD
    CONSTRAINT "images_file_pk_fkey" FOREIGN KEY ("file_pk") REFERENCES "files"("pk") ON DELETE
SET
    NULL;
