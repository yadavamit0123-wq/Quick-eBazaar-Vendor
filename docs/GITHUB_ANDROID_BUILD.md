# GitHub Actions — signed APK & AAB (Quick eBazaar Vendor)

Workflow: `.github/workflows/android-build.yml`  
Package: `com.pt.quickebazaarvendor`  

Use the same four GitHub secrets as the customer app (`ANDROID_KEYSTORE_*`, `prt.jks` base64).  
See `Quick-eBazaar/docs/GITHUB_ANDROID_BUILD.md` for full steps.

Artifacts: `quickebazaar-vendor-release-aab`, `quickebazaar-vendor-release-apk`.