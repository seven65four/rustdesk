fn main() {
    #[cfg(windows)]
    {
        use std::io::Write;
        let mut res = winres::WindowsResource::new();
        res.set_icon("../../res/icon.ico")
            .set("CompanyName", "FDL Solutions SRL")
            .set("FileDescription", "FDL QuickSupport")
            .set("FileVersion", env!("CARGO_PKG_VERSION"))
            .set("InternalName", "FDLQuickSupport")
            .set("OriginalFilename", "FDL-QuickSupport.exe")
            .set("ProductName", "FDL QuickSupport")
            .set("ProductVersion", env!("CARGO_PKG_VERSION"))
            .set_language(winapi::um::winnt::MAKELANGID(
                winapi::um::winnt::LANG_ENGLISH,
                winapi::um::winnt::SUBLANG_ENGLISH_US,
            ))
            .set_manifest_file("../../res/manifest.xml");
        match res.compile() {
            Err(e) => {
                write!(std::io::stderr(), "{}", e).unwrap();
                std::process::exit(1);
            }
            Ok(_) => {}
        }
    }
}
