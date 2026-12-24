#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct Node {
    struct Node *left;
    struct Node *right;
} Node;

static Node *make_tree(int depth) {
    Node *node = (Node *)malloc(sizeof(Node));
    if (depth <= 0) {
        node->left = NULL;
        node->right = NULL;
        return node;
    }
    node->left = make_tree(depth - 1);
    node->right = make_tree(depth - 1);
    return node;
}

static int64_t check_tree(const Node *node) {
    if (node->left == NULL) {
        return 1;
    }
    return 1 + check_tree(node->left) + check_tree(node->right);
}

static void free_tree(Node *node) {
    if (node->left != NULL) {
        free_tree(node->left);
        free_tree(node->right);
    }
    free(node);
}

int main(int argc, char **argv) {
    const int min_depth = 4;
    int max_depth = 18;
    if (argc > 1) {
        max_depth = atoi(argv[1]);
    }
    if (max_depth < min_depth + 2) {
        max_depth = min_depth + 2;
    }

    int stretch_depth = max_depth + 1;
    Node *stretch_tree = make_tree(stretch_depth);
    printf("%lld\n", (long long)check_tree(stretch_tree));
    free_tree(stretch_tree);

    Node *long_lived = make_tree(max_depth);

    for (int depth = min_depth; depth <= max_depth; depth += 2) {
        int iterations = 1 << (max_depth - depth + min_depth);
        int64_t check = 0;
        for (int i = 0; i < iterations; i++) {
            Node *tree = make_tree(depth);
            check += check_tree(tree);
            free_tree(tree);
        }
        printf("%lld\n", (long long)check);
    }

    printf("%lld\n", (long long)check_tree(long_lived));
    free_tree(long_lived);
    return 0;
}
