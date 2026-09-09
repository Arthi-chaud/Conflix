include ../.env
.EXPORT_ALL_VARIABLES:
POSTGRES_HOST=localhost
RABBITMQ_HOST=localhost
IMG_DIR=./test/data/img/

setup_env_vars:
	
test_setup: setup_env_vars
	docker run -d --rm --env-file ../.env -p 5432:5432 --name conflix-test-db postgres:alpine3.22
	docker run -d --rm --env-file ../.env \
		--env RABBITMQ_DEFAULT_USER=${RABBITMQ_USER} \
		--env RABBITMQ_DEFAULT_PASS=${RABBITMQ_PASSWORD} \
		-p 5672:5672 --name conflix-test-mq rabbitmq:4.3.5-alpine

RUN_TESTS=stack test conflix-api

test:
	$(RUN_TESTS)
test_watch: 
	$(RUN_TESTS) --file-watch

test_teardown:
	docker container stop conflix-test-db conflix-test-mq

.PHONY: test
