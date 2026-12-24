use std::env;

struct Node {
    left: Option<Box<Node>>,
    right: Option<Box<Node>>,
}

fn make_tree(depth: i32) -> Box<Node> {
    if depth <= 0 {
        Box::new(Node {
            left: None,
            right: None,
        })
    } else {
        Box::new(Node {
            left: Some(make_tree(depth - 1)),
            right: Some(make_tree(depth - 1)),
        })
    }
}

fn check_tree(node: &Node) -> i64 {
    match (&node.left, &node.right) {
        (Some(l), Some(r)) => 1 + check_tree(l) + check_tree(r),
        _ => 1,
    }
}

fn main() {
    let min_depth = 4;
    let mut max_depth = 18;
    if let Some(arg) = env::args().nth(1) {
        max_depth = arg.parse::<i32>().expect("invalid depth");
    }
    if max_depth < min_depth + 2 {
        max_depth = min_depth + 2;
    }

    let stretch_depth = max_depth + 1;
    {
        let stretch_tree = make_tree(stretch_depth);
        println!("{}", check_tree(&stretch_tree));
    }

    let long_lived = make_tree(max_depth);

    let mut depth = min_depth;
    while depth <= max_depth {
        let iterations = 1 << (max_depth - depth + min_depth);
        let mut check: i64 = 0;
        for _ in 0..iterations {
            let tree = make_tree(depth);
            check += check_tree(&tree);
        }
        println!("{}", check);
        depth += 2;
    }

    println!("{}", check_tree(&long_lived));
}
