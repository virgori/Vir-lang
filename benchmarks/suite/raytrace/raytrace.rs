use std::env;

#[derive(Clone, Copy)]
struct Vec3 { x: f64, y: f64, z: f64 }

#[inline] fn vec_sub(a: Vec3, b: Vec3) -> Vec3 { Vec3 { x: a.x - b.x, y: a.y - b.y, z: a.z - b.z } }
#[inline] fn vec_add(a: Vec3, b: Vec3) -> Vec3 { Vec3 { x: a.x + b.x, y: a.y + b.y, z: a.z + b.z } }
#[inline] fn vec_scale(a: Vec3, s: f64) -> Vec3 { Vec3 { x: a.x * s, y: a.y * s, z: a.z * s } }
#[inline] fn vec_dot(a: Vec3, b: Vec3) -> f64 { a.x * b.x + a.y * b.y + a.z * b.z }
#[inline] fn vec_norm(a: Vec3) -> Vec3 { vec_scale(a, 1.0 / vec_dot(a, a).sqrt()) }

#[inline]
fn hit_sphere(ro: Vec3, rd: Vec3, center: Vec3, radius: f64) -> f64 {
    let oc = vec_sub(ro, center);
    let b = vec_dot(oc, rd);
    let c = vec_dot(oc, oc) - radius * radius;
    let disc = b * b - c;
    if disc < 0.0 { return -1.0; }
    let t = -b - disc.sqrt();
    if t > 0.001 { t } else { -1.0 }
}

fn main() {
    let size: i64 = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(1024);
    if size < 8 { println!("invalid size"); return; }
    let ro = Vec3 { x: 0.0, y: 0.0, z: 0.0 };
    let light_dir = vec_norm(Vec3 { x: 0.5, y: 0.8, z: 0.6 });
    let s0 = Vec3 { x: -0.6, y: -0.1, z: -2.2 };
    let s1 = Vec3 { x: 0.65, y: 0.1, z: -2.5 };
    let s2 = Vec3 { x: 0.0, y: 0.55, z: -3.0 };
    let s3 = Vec3 { x: 0.0, y: -101.0, z: -2.5 };
    let inv_size = 2.0 / (size as f64);

    let (mut total_shade, mut hit_count) = (0i64, 0i64);
    for y in 0..size {
        let py = 1.0 - (y as f64 + 0.5) * inv_size;
        for x in 0..size {
            let px = (x as f64 + 0.5) * inv_size - 1.0;
            let rd = vec_norm(Vec3 { x: px, y: py, z: -1.5 });
            let mut best_t = 1_000_000.0;
            let mut hit_idx = -1;
            let t0 = hit_sphere(ro, rd, s0, 0.55);
            if t0 > 0.0 && t0 < best_t { best_t = t0; hit_idx = 0; }
            let t1 = hit_sphere(ro, rd, s1, 0.6);
            if t1 > 0.0 && t1 < best_t { best_t = t1; hit_idx = 1; }
            let t2 = hit_sphere(ro, rd, s2, 0.5);
            if t2 > 0.0 && t2 < best_t { best_t = t2; hit_idx = 2; }
            let t3 = hit_sphere(ro, rd, s3, 100.0);
            if t3 > 0.0 && t3 < best_t { best_t = t3; hit_idx = 3; }

            if hit_idx >= 0 {
                hit_count += 1;
                let hit_pos = vec_add(ro, vec_scale(rd, best_t));
                let center = match hit_idx { 0 => s0, 1 => s1, 2 => s2, _ => s3 };
                let normal = vec_norm(vec_sub(hit_pos, center));
                let ndotl = vec_dot(normal, light_dir);
                if ndotl > 0.0 { total_shade += (ndotl * 255.0) as i64; }
            }
        }
    }
    println!("{}\n{}", hit_count, total_shade);
}
