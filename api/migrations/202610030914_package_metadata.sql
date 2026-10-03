CREATE SEQUENCE package_metadata_pk_seq;

CREATE TABLE IF NOT EXISTS "package_metadata" (
    "pk" integer PRIMARY KEY DEFAULT nextval('package_metadata_pk_seq'),
    "description" text,
    "tagline" text,
    "rating" smallint,
    "tmdb_id" integer,
    "package_pk" integer NOT NULL,
    CONSTRAINT "package_metadata_fk_unique" UNIQUE("package_pk")
);

ALTER TABLE
    "package_metadata"
ADD
    CONSTRAINT "package_metadata_fk" FOREIGN KEY ("package_pk") REFERENCES "packages"("pk") ON DELETE CASCADE;
