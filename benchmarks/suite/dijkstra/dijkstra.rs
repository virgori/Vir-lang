use std::env;

fn main() {
    let n: usize = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(200_000);
    if n < 8 { println!("invalid n"); return; }
    const DEG: usize = 4;
    const INF: i64 = 1_000_000_000_000_000;
    let edges = n * DEG;
    let heap_cap = edges + n + 16;

    let mut edge_to = vec![0usize; edges];
    let mut edge_w = vec![0i64; edges];
    let mut dist = vec![INF; n];
    let mut heap_dist = vec![0i64; heap_cap];
    let mut heap_node = vec![0usize; heap_cap];

    let mut seed: i64 = 246_813_579;
    for u in 0..n {
        let base = u * DEG;
        edge_to[base] = (u + 1) % n;
        edge_w[base] = 1 + ((u % 7) as i64);
        for e in 1..DEG {
            seed = (seed * 1_103_515_245 + 12_345) & 2_147_483_647;
            let v = (seed as usize) % n;
            seed = (seed * 1_103_515_245 + 12_345) & 2_147_483_647;
            let w = 1 + ((seed >> 8) % 100);
            edge_to[base + e] = v;
            edge_w[base + e] = w;
        }
    }

    dist[0] = 0;
    heap_dist[0] = 0;
    heap_node[0] = 0;
    let mut heap_size = 1usize;

    while heap_size > 0 {
        let d = heap_dist[0];
        let cur = heap_node[0];
        heap_size -= 1;
        if heap_size > 0 {
            let last_d = heap_dist[heap_size];
            let last_n = heap_node[heap_size];
            let mut pos = 0usize;
            loop {
                let left = pos * 2 + 1;
                if left >= heap_size { break; }
                let mut best = left;
                let right = left + 1;
                if right < heap_size && heap_dist[right] < heap_dist[left] { best = right; }
                let best_d = heap_dist[best];
                if last_d <= best_d { break; }
                heap_dist[pos] = best_d;
                heap_node[pos] = heap_node[best];
                pos = best;
            }
            heap_dist[pos] = last_d;
            heap_node[pos] = last_n;
        }

        if d > dist[cur] { continue; }

        let base = cur * DEG;
        for e in 0..DEG {
            let nxt = edge_to[base + e];
            let nd = d + edge_w[base + e];
            if nd < dist[nxt] {
                dist[nxt] = nd;
                let mut pos = heap_size;
                heap_size += 1;
                while pos > 0 {
                    let parent = (pos - 1) >> 1;
                    let pd = heap_dist[parent];
                    if nd >= pd { break; }
                    heap_dist[pos] = pd;
                    heap_node[pos] = heap_node[parent];
                    pos = parent;
                }
                heap_dist[pos] = nd;
                heap_node[pos] = nxt;
            }
        }
    }

    let mut sum_dist = 0i64;
    let mut max_dist = 0i64;
    for &di in &dist {
        sum_dist += di;
        if di > max_dist { max_dist = di; }
    }
    println!("{}\n{}", sum_dist, max_dist);
}
