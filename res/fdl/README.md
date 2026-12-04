# FDL QuickSupport for Windows

FDL QuickSupport is based on RustDesk 1.5.3, commit `95cca3f661f635b3cc85c04935fe8d96d8f432ef`. The root [LICENCE](../../LICENCE) applies. The exact source commit used by an Actions run, its Git submodules and the build workflow are needed to reproduce that run.

The portable client uses `relay.fdlsolutions.com.do` as the ID server on TCP/UDP 21116 and the same host on TCP 21117 as the relay. The build includes FDL's public relay key. The client requests local approval for incoming support sessions and disables installation. Close the app and remove the downloaded executable to remove the portable launcher. For a managed device, contact FDL before clearing per-user settings or logs.

## Windows QA build

Use [FDL QuickSupport Windows x64](../../.github/workflows/fdl-quicksupport-windows.yml). The initial push to the dedicated development branch runs the build and uploads an unsigned QA artifact and its SHA-256 separately. Manual dispatch keeps signing off by default. The Windows job restores the upstream generated Flutter/Rust bridge and uses the Rust, LLVM, Flutter, vcpkg and engine versions from the upstream x64 build. On a Windows x64 build machine with those dependencies and the generated bridge in place, run:

```powershell
pwsh -File res/fdl/build-windows.ps1
pwsh -File res/fdl/verify-windows.ps1 -Path dist/unsigned/FDL-QuickSupport.exe
```

The support technician can use the official RustDesk application configured with the same FDL ID server and public key. On a separate Windows test device, open the candidate, check that it registers an ID with FDL, reject one connection and accept the next. Confirm screen/control, relay use and clean exit. A connection test requires working TCP 21115, TCP and UDP 21116, and TCP 21117. The administrative panel runs separately from the client connection.

## Release review

Use the exact source commit and a versioned release when distributing the corresponding binary. Include the license, a link to the source commit, the code signing policy and a SHA-256 generated from the distributed executable. SignPath approval, the signed Windows build and the support session test are pending. The workflow uploads QA artifacts and has no release publishing step.
