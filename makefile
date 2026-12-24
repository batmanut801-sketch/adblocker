xcrun -sdk iphoneos clang -arch arm64 \
  -dynamiclib \
  -fobjc-arc \
  -framework Foundation \
  -install_name @executable_path/AdTrackerBlocker.dylib \
  Tweak.m -o AdTrackerBlocker.dylib
