GRADLEW = ./gradlew
APK_PATH = build/Milliways.apk

.PHONY: build lint clean

build:
	$(GRADLEW) assembleDebug
	mkdir -p $(dir $(APK_PATH))
	cp app/build/outputs/apk/debug/app-debug.apk $(APK_PATH)
	@echo "Created $(APK_PATH)"

lint:
	$(GRADLEW) lint
	@echo "Lint report: app/build/reports/lint-results-debug.html"

clean:
	$(GRADLEW) clean
	rm -f $(APK_PATH)
