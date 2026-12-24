use std::env;
const SOLAR_MASS: f64 = 4.0 * 3.141592653589793 * 3.141592653589793;
const DAYS_PER_YEAR: f64 = 365.24;
fn energy(b: &[[f64; 7]; 5]) -> f64 {
    let mut e = 0.0;
    for i in 0..5 {
        e += 0.5 * b[i][6] * (b[i][3]*b[i][3] + b[i][4]*b[i][4] + b[i][5]*b[i][5]);
        for j in (i + 1)..5 {
            let (dx, dy, dz) = (b[i][0]-b[j][0], b[i][1]-b[j][1], b[i][2]-b[j][2]);
            e -= b[i][6] * b[j][6] / (dx*dx + dy*dy + dz*dz).sqrt();
        }
    }
    e
}
fn advance(b: &mut [[f64; 7]; 5], dt: f64) {
    for i in 0..5 {
        for j in (i + 1)..5 {
            let (dx, dy, dz) = (b[i][0]-b[j][0], b[i][1]-b[j][1], b[i][2]-b[j][2]);
            let d2 = dx*dx + dy*dy + dz*dz;
            let mag = dt / (d2 * d2.sqrt());
            let (mi, mj) = (b[i][6], b[j][6]);
            b[i][3] -= dx * mj * mag; b[i][4] -= dy * mj * mag; b[i][5] -= dz * mj * mag;
            b[j][3] += dx * mi * mag; b[j][4] += dy * mi * mag; b[j][5] += dz * mi * mag;
        }
    }
    for i in 0..5 {
        b[i][0] += dt * b[i][3]; b[i][1] += dt * b[i][4]; b[i][2] += dt * b[i][5];
    }
}
fn main() {
    let steps: i64 = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(5000000);
    if steps < 1 { println!("invalid steps"); return; }
    let mut b: [[f64; 7]; 5] = [
    [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*SOLAR_MASS],
    [4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694*DAYS_PER_YEAR, 0.00769901118419740425*DAYS_PER_YEAR, -0.0000690460016972063023*DAYS_PER_YEAR, 0.000954791938424326609*SOLAR_MASS],
    [8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411*DAYS_PER_YEAR, 0.00499852801234917238*DAYS_PER_YEAR, 0.0000230417297573763929*DAYS_PER_YEAR, 0.000285885980666130812*SOLAR_MASS],
    [12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618*DAYS_PER_YEAR, 0.00237847173959480950*DAYS_PER_YEAR, -0.0000296589568540237556*DAYS_PER_YEAR, 0.0000436624404335156298*SOLAR_MASS],
    [15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322*DAYS_PER_YEAR, 0.00162824170038242295*DAYS_PER_YEAR, -0.0000951592254519715870*DAYS_PER_YEAR, 0.0000515138902046611451*SOLAR_MASS],
    ];
    let (mut px, mut py, mut pz) = (0.0, 0.0, 0.0);
    for i in 0..5 { px += b[i][3]*b[i][6]; py += b[i][4]*b[i][6]; pz += b[i][5]*b[i][6]; }
    b[0][3] = -px / SOLAR_MASS; b[0][4] = -py / SOLAR_MASS; b[0][5] = -pz / SOLAR_MASS;
    println!("{}", (energy(&b) * 1000000000.0) as i64);
    for _ in 0..steps { advance(&mut b, 0.01); }
    println!("{}", (energy(&b) * 1000000000.0) as i64);
}
