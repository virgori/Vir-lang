#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct Node {
    struct Node *left;
    struct Node *right;
} Node;

typedef struct Arena {
    uint8_t *base;
    size_t offset;
    size_t cap;
} Arena;

static inline Node *arena_alloc_node(Arena *a) {
    Node *n = (Node *)(a->base + a->offset);
    a->offset += sizeof(Node);
    return n;
}

static Node *make_tree(Arena *a, int depth) {
    Node *node = arena_alloc_node(a);
    if (depth <= 0) {
        node->left = NULL;
        node->right = NULL;
        return node;
    }
    node->left = make_tree(a, depth - 1);
    node->right = make_tree(a, depth - 1);
    return node;
}

static int64_t check_tree(const Node *node) {
    if (node->left == NULL) return 1;
    return 1 + check_tree(node->left) + check_tree(node->right);
}

int main(int argc, char **argv) {
    const int min_depth = 4;
    int max_depth = argc > 1 ? atoi(argv[1]) : 18;
    if (max_depth < min_depth + 2) max_depth = min_depth + 2;

    size_t max_nodes = (1ULL << (max_depth + 2)) * sizeof(Node);
    Arena scratch = { (uint8_t *)malloc(max_nodes), 0, max_nodes };
    Arena long_arena = { (uint8_t *)malloc(max_nodes), 0, max_nodes };

    int stretch_depth = max_depth + 1;
    Node *stretch_tree = make_tree(&scratch, stretch_depth);
    printf("%lld\n", (long long)check_tree(stretch_tree));
    scratch.offset = 0;

    Node *long_lived = make_tree(&long_arena, max_depth);

    for (int depth = min_depth; depth <= max_depth; depth += 2) {
        int iterations = 1 << (max_depth - depth + min_depth);
        int64_t check = 0;
        for (int i = 0; i < iterations; i++) {
            scratch.offset = 0;
            Node *tree = make_tree(&scratch, depth);
            check += check_tree(tree);
        }
        printf("%lld\n", (long long)check);
    }

    printf("%lld\n", (long long)check_tree(long_lived));
    free(scratch.base);
    free(long_arena.base);
    return 0;
}
