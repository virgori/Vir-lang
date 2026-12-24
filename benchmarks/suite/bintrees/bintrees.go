package main

import (
	"fmt"
	"os"
	"strconv"
)

type Node struct {
	left  *Node
	right *Node
}

func makeTree(depth int) *Node {
	if depth <= 0 {
		return &Node{}
	}
	return &Node{
		left:  makeTree(depth - 1),
		right: makeTree(depth - 1),
	}
}

func checkTree(n *Node) int64 {
	if n.left == nil {
		return 1
	}
	return 1 + checkTree(n.left) + checkTree(n.right)
}

func main() {
	const minDepth = 4
	maxDepth := 18
	if len(os.Args) > 1 {
		v, err := strconv.Atoi(os.Args[1])
		if err == nil {
			maxDepth = v
		}
	}
	if maxDepth < minDepth+2 {
		maxDepth = minDepth + 2
	}

	stretchDepth := maxDepth + 1
	stretchTree := makeTree(stretchDepth)
	fmt.Println(checkTree(stretchTree))
	stretchTree = nil

	longLived := makeTree(maxDepth)

	for depth := minDepth; depth <= maxDepth; depth += 2 {
		iterations := 1 << (maxDepth - depth + minDepth)
		var check int64 = 0
		for i := 0; i < iterations; i++ {
			tree := makeTree(depth)
			check += checkTree(tree)
		}
		fmt.Println(check)
	}

	fmt.Println(checkTree(longLived))
}
