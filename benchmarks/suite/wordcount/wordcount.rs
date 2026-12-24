use std::env;

fn main() {
    let size: usize = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(33_554_432);
    if size < 16 { println!("invalid size"); return; }
    const TABLE_CAP: usize = 131_072;
    const TABLE_MASK: usize = 131_071;

    let mut buf = vec![0u8; size + 1];
    let mut slot_off = vec![0usize; TABLE_CAP];
    let mut slot_len = vec![0usize; TABLE_CAP];
    let mut slot_cnt = vec![0i64; TABLE_CAP];

    let mut seed: i64 = 135_792_468;
    let mut pos = 0usize;
    while pos < size {
        seed = (seed * 1_103_515_245 + 12_345) & 2_147_483_647;
        let wlen = 3 + (((seed >> 16) & 3) as usize);
        let mut k = 0;
        while k < wlen && pos < size {
            seed = (seed * 1_103_515_245 + 12_345) & 2_147_483_647;
            buf[pos] = (97 + ((seed >> 16) & 7)) as u8;
            pos += 1;
            k += 1;
        }
        if pos < size {
            buf[pos] = 32;
            pos += 1;
        }
    }

    let mut word_count = 0i64;
    let mut distinct_count = 0i64;
    let mut i = 0usize;
    while i < size {
        while i < size && buf[i] == 32 { i += 1; }
        if i >= size { break; }
        let start = i;
        let mut h: u32 = 2_166_136_261;
        while i < size {
            let ch = buf[i];
            if ch == 32 { break; }
            h = (h ^ ch as u32).wrapping_mul(16_777_619);
            i += 1;
        }
        let wlen = i - start;
        word_count += 1;

        let mut slot = (h as usize) & TABLE_MASK;
        loop {
            let cur_len = slot_len[slot];
            if cur_len == 0 {
                slot_off[slot] = start;
                slot_len[slot] = wlen;
                slot_cnt[slot] = 1;
                distinct_count += 1;
                break;
            }
            if cur_len == wlen && buf[slot_off[slot]..slot_off[slot] + wlen] == buf[start..start + wlen] {
                slot_cnt[slot] += 1;
                break;
            }
            slot = (slot + 1) & TABLE_MASK;
        }
    }

    let max_freq = *slot_cnt.iter().max().unwrap_or(&0);
    println!("{}\n{}\n{}", word_count, distinct_count, max_freq);
}
