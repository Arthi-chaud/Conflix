CREATE SEQUENCE artist_metadata_pk_seq;

CREATE TABLE IF NOT EXISTS "artist_metadata" (
    "pk" integer PRIMARY KEY DEFAULT nextval('artist_metadata_pk_seq'),
    "description" text,
    "discogs_id" integer,
    "artist_pk" integer NOT NULL,
    CONSTRAINT "artist_metadata_fk_unique" UNIQUE("artist_pk")
);

ALTER TABLE
    "artist_metadata"
ADD
    CONSTRAINT "artist_metadata_fk" FOREIGN KEY ("artist_pk") REFERENCES "artists"("pk") ON DELETE CASCADE;
