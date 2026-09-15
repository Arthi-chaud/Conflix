include ../.env
export 
	
test_setup: 

RUN_TESTS=stack test conflix-matcher

test:
	$(RUN_TESTS)

test_watch: 
	$(RUN_TESTS) --file-watch

test_teardown:

.PHONY: test
