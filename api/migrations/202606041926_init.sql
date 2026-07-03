CREATE TYPE "image_type" AS ENUM('poster', 'banner', 'avatar', 'thumbnail');

CREATE TABLE IF NOT EXISTS "images" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "type" "image_type" NOT NULL,
    "blurhash" varchar(40),
    "aspect_ratio" double precision,
    "colors" integer [],
    CONSTRAINT "image_id_unique" UNIQUE("id"),
    CONSTRAINT "image_aspect_ratio_pos" CHECK (
        0 < "images"."aspect_ratio"
        AND "images"."aspect_ratio" <= 1
    )
);

CREATE INDEX IF NOT EXISTS "images_id_index" ON "images"("id");

CREATE INDEX IF NOT EXISTS "images_pk_index" ON "images"("pk");

CREATE TYPE "video_quality" AS ENUM(
    '8k',
    '4k',
    '2k',
    '1080p',
    '720p',
    '576p',
    '480p',
    '360p',
    '240p',
    'other'
);

CREATE TABLE IF NOT EXISTS "files" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "path" text NOT NULL,
    "quality" "video_quality",
    "duration" integer,
    "registered_at" timestamp WITH time zone DEFAULT NOW() NOT NULL,
    CONSTRAINT "file_id_unique" UNIQUE("id"),
    CONSTRAINT "file_path_unique" UNIQUE("path")
);

CREATE INDEX IF NOT EXISTS "files_id_index" ON "files"("id");

CREATE INDEX IF NOT EXISTS "files_pk_index" ON "files"("pk");

CREATE INDEX IF NOT EXISTS "files_ts_index" ON "files"("registered_at");

CREATE TABLE IF NOT EXISTS "artists" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "name" text NOT NULL,
    "registered_at" timestamp WITH time zone DEFAULT NOW() NOT NULL,
    "image_pk" integer,
    CONSTRAINT "artists_id_unique" UNIQUE("id"),
    CONSTRAINT "artists_name_unique" UNIQUE("name")
);

ALTER TABLE
    "artists"
ADD
    CONSTRAINT "artists_fk_image_pk" FOREIGN KEY ("image_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

CREATE INDEX IF NOT EXISTS "artists_id_index" ON "artists"("id");

CREATE INDEX IF NOT EXISTS "artists_pk_index" ON "artists"("pk");

CREATE INDEX IF NOT EXISTS "artists_name_index" ON "artists"("name");

CREATE INDEX IF NOT EXISTS "artists_ts_index" ON "artists"("registered_at");

CREATE TABLE "packages" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "name" text NOT NULL,
    "registered_at" timestamp WITH time zone DEFAULT NOW() NOT NULL,
    "release_date" timestamp WITH time zone,
    "poster_pk" integer,
    "banner_pk" integer,
    "artist_pk" integer NOT NULL,
    CONSTRAINT "packages_id_unique" UNIQUE("id"),
    CONSTRAINT "packages_name_artist_pk_unique" UNIQUE("artist_pk", "name")
);

ALTER TABLE
    "packages"
ADD
    CONSTRAINT "packages_fk_poster_pk" FOREIGN KEY ("poster_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

ALTER TABLE
    "packages"
ADD
    CONSTRAINT "packages_fk_banner_pk" FOREIGN KEY ("banner_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

ALTER TABLE
    "packages"
ADD
    CONSTRAINT "packages_fk_artist_pk" FOREIGN KEY ("artist_pk") REFERENCES "artists"("pk");

CREATE INDEX IF NOT EXISTS "packages_id_index" ON "packages"("id");

CREATE INDEX IF NOT EXISTS "packages_pk_index" ON "packages"("pk");

CREATE INDEX IF NOT EXISTS "packages_name_index" ON "packages"("name");

CREATE INDEX IF NOT EXISTS "packages_ts_index" ON "packages"("registered_at");

CREATE INDEX IF NOT EXISTS "packages_rd_index" ON "packages"("release_date");

CREATE TYPE "movie_type" AS ENUM('concert', 'documentary', 'movie', 'other');

CREATE TABLE "movies" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "name" text NOT NULL,
    "type" "movie_type" NOT NULL,
    "registered_at" timestamp WITH time zone DEFAULT NOW() NOT NULL,
    "thumbnail_pk" integer,
    "package_pk" integer NOT NULL,
    "artist_pk" integer NOT NULL,
    "file_pk" integer NOT NULL,
    CONSTRAINT "movies_id_unique" UNIQUE("id"),
    CONSTRAINT "movies_name_artist_pk_unique" UNIQUE("artist_pk", "name")
);

CREATE INDEX IF NOT EXISTS "movies_id_index" ON "movies"("id");

CREATE INDEX IF NOT EXISTS "movies_pk_index" ON "movies"("pk");

CREATE INDEX IF NOT EXISTS "movies_name_index" ON "movies"("name");

CREATE INDEX IF NOT EXISTS "movies_ts_index" ON "movies"("registered_at");

ALTER TABLE
    "movies"
ADD
    CONSTRAINT "movies_fk_artist_pk" FOREIGN KEY ("artist_pk") REFERENCES "artists"("pk");

ALTER TABLE
    "movies"
ADD
    CONSTRAINT "movies_fk_package_pk" FOREIGN KEY ("package_pk") REFERENCES "packages"("pk");

ALTER TABLE
    "movies"
ADD
    CONSTRAINT "movies_fk_thumbnail_pk" FOREIGN KEY ("thumbnail_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

ALTER TABLE
    "movies"
ADD
    CONSTRAINT "movies_fk_file_pk" FOREIGN KEY ("file_pk") REFERENCES "files"("pk") ON DELETE CASCADE;

CREATE TABLE "chapters" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "name" text NOT NULL,
    "thumbnail_pk" integer,
    "start_time" integer NOT NULL,
    "end_time" integer NOT NULL,
    "movie_pk" integer NOT NULL,
    CONSTRAINT "chapters_id_unique" UNIQUE("id"),
    CONSTRAINT "chapters_times_pos" CHECK (
        "chapters"."start_time" >= 0
        AND "chapters"."end_time" >= 0
    ),
    CONSTRAINT "chapters_movie_pk_time_unique" UNIQUE("movie_pk", "start_time", "end_time")
);

CREATE INDEX IF NOT EXISTS "chapters_id_index" ON "chapters"("id");

CREATE INDEX IF NOT EXISTS "chapters_pk_index" ON "chapters"("pk");

CREATE INDEX IF NOT EXISTS "chapters_start_time_index" ON "chapters"("start_time");

ALTER TABLE
    "chapters"
ADD
    CONSTRAINT "chapters_fk_thumbnail_pk" FOREIGN KEY ("thumbnail_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

ALTER TABLE
    "chapters"
ADD
    CONSTRAINT "chapters_fk_movie_pk" FOREIGN KEY ("movie_pk") REFERENCES "movies"("pk") ON DELETE CASCADE;

CREATE TYPE "extra_type" AS enum(
    'trailer',
    'interview',
    'behind_the_scenes',
    'music_video',
    'alternate_view',
    'backdrops',
    'performance',
    'other'
);

CREATE TABLE "extras" (
    "pk" serial PRIMARY KEY,
    "id" uuid DEFAULT uuidv4() NOT NULL,
    "name" text NOT NULL,
    "type" "extra_type" NOT NULL,
    "index" smallint,
    "registered_at" timestamp WITH time zone DEFAULT NOW() NOT NULL,
    "thumbnail_pk" integer,
    "package_pk" integer NOT NULL,
    "artist_pk" integer NOT NULL,
    "file_pk" integer NOT NULL,
    CONSTRAINT "extras_id_unique" UNIQUE("id"),
    CONSTRAINT "extras_name_package_pk_unique" UNIQUE("package_pk", "name")
);

CREATE INDEX IF NOT EXISTS "extras_id_index" ON "extras"("id");

CREATE INDEX IF NOT EXISTS "extras_pk_index" ON "extras"("pk");

CREATE INDEX IF NOT EXISTS "extras_name_index" ON "extras"("name");

CREATE INDEX IF NOT EXISTS "extras_ts_index" ON "extras"("registered_at");

CREATE INDEX IF NOT EXISTS "extras_index_index" ON "extras"("index");

ALTER TABLE
    "extras"
ADD
    CONSTRAINT "extras_fk_artist_pk" FOREIGN KEY ("artist_pk") REFERENCES "artists"("pk");

ALTER TABLE
    "extras"
ADD
    CONSTRAINT "extras_fk_package_pk" FOREIGN KEY ("package_pk") REFERENCES "packages"("pk");

ALTER TABLE
    "extras"
ADD
    CONSTRAINT "extras_fk_thumbnail_pk" FOREIGN KEY ("thumbnail_pk") REFERENCES "images"("pk") ON DELETE
SET
    NULL;

ALTER TABLE
    "extras"
ADD
    CONSTRAINT "extras_fk_file_pk" FOREIGN KEY ("file_pk") REFERENCES "files"("pk") ON DELETE CASCADE;
