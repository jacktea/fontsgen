use std::{
    env,
    fs,
    path::{Path, PathBuf},
    process::{Command, exit},
};

fn fatal(msg: &str) -> ! {
    eprintln!("Error: {}", msg);
    exit(1);
}

fn clean_dir(dir: &Path) {
    if !dir.exists() {
        fs::create_dir_all(dir).unwrap_or_else(|e| {
            fatal(&format!("create out dir failed: {}", e))
        });
        return;
    }

    for entry in fs::read_dir(dir).unwrap_or_else(|e| {
        fatal(&format!("read out dir failed: {}", e))
    }) {
        let entry = entry.unwrap();
        let path = entry.path();
        if let Err(e) = fs::remove_dir_all(&path).or_else(|_| fs::remove_file(&path)) {
            fatal(&format!("remove {:?} failed: {}", path, e));
        }
    }
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() != 3 {
        eprintln!("Usage: {} <fonts_dir> <out_dir>", args[0]);
        exit(1);
    }

    let fonts_dir = PathBuf::from(&args[1]);
    let out_dir = PathBuf::from(&args[2]);

    if !fonts_dir.is_dir() {
        fatal(&format!("fonts dir not found: {:?}", fonts_dir));
    }

    clean_dir(&out_dir);

    for sub in ["x2t", "fonts", "font_thumbs"] {
        fs::create_dir_all(out_dir.join(sub)).unwrap_or_else(|e| {
            fatal(&format!("create sub dir {} failed: {}", sub, e))
        });
    }

    eprintln!("Fonts dir : {:?}", fonts_dir);
    eprintln!("Output dir: {:?}", out_dir);

    let status = Command::new("/opt/allfontsgen/allfontsgen")
        .arg("--use-system=false")
        .arg(format!("--input={}", fonts_dir.display()))
        .arg(format!(
            "--allfonts={}",
            out_dir.join("x2t/AllFonts.js").display()
        ))
        .arg(format!(
            "--allfonts-web={}",
            out_dir.join("AllFonts.js").display()
        ))
        .arg(format!(
            "--selection={}",
            out_dir.join("font_selection.bin").display()
        ))
        .arg(format!(
            "--output-web={}",
            out_dir.join("fonts").display()
        ))
        .arg(format!(
            "--images={}",
            out_dir.join("font_thumbs").display()
        ))
        .env("LD_LIBRARY_PATH", "/opt/allfontsgen/lib")
        .status()
        .unwrap_or_else(|e| fatal(&format!("exec allfontsgen failed: {}", e)));

    if !status.success() {
        exit(status.code().unwrap_or(1));
    }
}

