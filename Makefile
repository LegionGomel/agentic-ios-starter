.PHONY: generate test verify open clean

generate:
	xcodegen generate

test:
	./scripts/test.sh

verify:
	./scripts/verify.sh

open:
	open SpecBoard.xcodeproj

clean:
	rm -rf .build SpecBoard.xcodeproj
