use std::env;
fn main() {
    let passes: i32 = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(8);
    if passes < 1 { println!("invalid passes"); return; }
    const SIZE: usize = 67108864;
    let mut table = [0u32; 256];
    for n in 0..256u32 {
        let mut c = n;
        for _ in 0..8 { c = if c & 1 == 1 { 0xEDB88320 ^ (c >> 1) } else { c >> 1 }; }
        table[n as usize] = c;
    }
    let mut buf = vec![0u8; SIZE];
    for i in 0..SIZE { buf[i] = ((i * 31 + (i >> 7)) & 255) as u8; }
    let mut crc: u32 = 0xFFFFFFFF;
    for _ in 0..passes {
        for i in 0..SIZE { crc = table[((crc ^ buf[i] as u32) & 255) as usize] ^ (crc >> 8); }
    }
    println!("{}", crc ^ 0xFFFFFFFF);
}
