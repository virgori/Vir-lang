use std::env;
use std::process::ExitCode;

const DEFAULT_LIMIT: i64 = 1_000_000_000;

#[inline(always)]
fn optimizer_barrier(mut value: i64) -> i64 {
    // Keep the counted loop observable to LLVM without adding a runtime
    // instruction. The in/out register value is unchanged by the empty asm.
    unsafe {
        std::arch::asm!(
            "/* {value} */",
            value = inout(reg) value,
            options(nomem, nostack, preserves_flags)
        );
    }
    value
}

#[inline(never)]
fn count_to(limit: i64) -> i64 {
    let mut value = 0_i64;
    while value < limit {
        value = optimizer_barrier(value + 1);
    }
    value
}

fn main() -> ExitCode {
    let limit = match env::args().nth(1) {
        Some(argument) => match argument.parse::<i64>() {
            Ok(value) if value >= 0 => value,
            _ => {
                eprintln!("limit must be a non-negative 64-bit integer");
                return ExitCode::from(2);
            }
        },
        None => DEFAULT_LIMIT,
    };

    println!("{}", count_to(limit));
    ExitCode::SUCCESS
}
