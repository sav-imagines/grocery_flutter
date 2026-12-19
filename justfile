run:
  flutter run

build:

publish:
  flutter build apk
  cp ./build/app/outputs/apk/release/app-release.apk ./build/app/outputs/apk/release/app-release.apknt

publish-upload: publish upload-build

upload-build:
  curl -T ./build/app/outputs/apk/release/app-release.apk https://files.savimagines.nl/Upload/app-release/

start-emulator:
  emulator -avd psp &> /dev/null &

gen:
  dart run build_runner build

gen-watch:
  dart run build_runner watch
