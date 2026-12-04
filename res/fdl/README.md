# FDL QuickSupport for Windows

FDL QuickSupport is based on RustDesk 1.5.3, commit `95cca3f661f635b3cc85c04935fe8d96d8f432ef`. The root [LICENCE](../../LICENCE) applies. The exact source commit used by an Actions run, its Git submodules and the build workflow are needed to reproduce that run.

The clients connect to the FDL ID server at `relay.fdlsolutions.com.do` on TCP/UDP 21116 and to the relay on TCP 21117. Open the executable and share the displayed RustDesk ID with the technician. Accept only the expected support request. Close the app and remove the downloaded file to remove the portable launcher.

## Windows variants

- **x86, 32-bit:** original RustDesk Sciter executable, verified against the upstream SHA-256 and signed by the upstream publisher. The filename supplies the FDL configuration. Keep the provided filename when downloading or copying the file.
- **x64 and ARM64:** FDL builds with the relay configuration embedded. Incoming support requires approval from the recipient, and installation of the unattended service is disabled. SignPath Foundation will be the publisher once the project is accepted and the signed releases are approved.

## Windows QA build

Use [FDL QuickSupport Windows](../../.github/workflows/fdl-quicksupport-windows.yml). A push to the dedicated branch verifies the vendor-signed x86 artifact and builds unsigned QA executables for x64 and ARM64. Each architecture has its own Actions artifacts. On a native Windows build machine with the workflow dependencies and generated bridge in place, use the corresponding architecture:

```powershell
pwsh -File res/fdl/build-windows.ps1 -Architecture x64
pwsh -File res/fdl/verify-windows.ps1 -Architecture x64 -Path dist/unsigned/FDL-QuickSupport.exe
```

The support technician can use RustDesk configured with the same FDL ID server and public key. For each architecture, open its candidate on a representative device, confirm that it registers an ID with FDL, reject one connection and accept the next. Confirm screen/control, relay use and clean exit. A connection test requires working TCP 21115, TCP and UDP 21116, and TCP 21117. The administrative panel runs separately from the client connection.

## Release review

Use the exact source commit and a versioned release when distributing the FDL x64 and ARM64 builds. Include the license, the code signing policy and a SHA-256 generated from the signed files. For x86, include the upstream release attribution and keep the filename that carries the relay configuration. [Production signing](RELEASE-SIGNING.md)
