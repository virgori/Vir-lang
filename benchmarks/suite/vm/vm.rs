use std::env;

fn emit_op(code: &mut [i64], idx: usize, op: i64, a: i64, b: i64, c: i64) {
    let off = idx * 4;
    code[off] = op; code[off + 1] = a; code[off + 2] = b; code[off + 3] = c;
}

fn main() {
    let iters: i64 = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(10_000_000);
    if iters < 1 { println!("invalid iters"); return; }
    let mut code = [0i64; 32 * 4];
    let mut regs = [0i64; 16];

    emit_op(&mut code, 0, 1, 0, iters, 0);
    emit_op(&mut code, 1, 1, 1, 1, 0);
    emit_op(&mut code, 2, 1, 2, 1234567, 0);
    emit_op(&mut code, 3, 1, 3, 2654435761, 0);
    emit_op(&mut code, 4, 3, 2, 2, 0);
    emit_op(&mut code, 5, 6, 2, 2, 3);
    emit_op(&mut code, 6, 9, 4, 2, 1);
    emit_op(&mut code, 7, 10, 5, 2, 3);
    emit_op(&mut code, 8, 3, 2, 4, 5);
    emit_op(&mut code, 9, 11, 2, 2, 2147483647);
    emit_op(&mut code, 10, 4, 0, 0, 1);
    emit_op(&mut code, 11, 15, 0, 4, 0);
    emit_op(&mut code, 12, 0, 0, 0, 0);

    let mut pc = 0usize;
    let mut running = true;
    while running {
        let off = pc * 4;
        let (op, a, b, c) = (code[off], code[off + 1] as usize, code[off + 2], code[off + 3]);
        pc += 1;
        match op {
            0 => running = false,
            1 => regs[a] = b,
            2 => regs[a] = regs[b as usize],
            3 => regs[a] = regs[b as usize].wrapping_add(regs[c as usize]),
            4 => regs[a] = regs[b as usize].wrapping_sub(regs[c as usize]),
            5 => regs[a] = regs[b as usize].wrapping_mul(regs[c as usize]),
            6 => regs[a] = regs[b as usize] ^ regs[c as usize],
            7 => regs[a] = regs[b as usize] & regs[c as usize],
            8 => regs[a] = regs[b as usize] | regs[c as usize],
            9 => regs[a] = regs[b as usize].wrapping_shl(c as u32),
            10 => regs[a] = ((regs[b as usize] as u64) >> (c as u32)) as i64,
            11 => regs[a] = regs[b as usize] & c,
            12 => regs[a] = regs[a].wrapping_add(1),
            13 => regs[a] = regs[a].wrapping_sub(1),
            14 => if regs[a] == 0 { pc = b as usize; },
            15 => if regs[a] != 0 { pc = b as usize; },
            _ => running = false,
        }
    }
    println!("{}", regs[2]);
}
