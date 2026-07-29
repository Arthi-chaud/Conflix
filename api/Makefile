test_setup:
	docker run -d --rm --env-file ../.env -p 5432:5432 --name conflix-test-db postgres:alpine3.22

test:
	POSTGRES_HOST=localhost IMG_DIR=./test/data/img/ env `cat ../.env | xargs` stack test conflix-api

test_watch:
	POSTGRES_HOST=localhost IMG_DIR=./test/data/img/ env `cat ../.env | xargs` stack test --file-watch conflix-api

test_teardown:
	docker container stop conflix-test-db

.PHONY: test
