#include <cstdint>
#include <cstdlib>
#include <iostream>

struct Node {
    Node *left;
    Node *right;
};

static Node *make_tree(int depth) {
    if (depth <= 0) {
        return new Node{nullptr, nullptr};
    }
    return new Node{make_tree(depth - 1), make_tree(depth - 1)};
}

static int64_t check_tree(const Node *node) {
    if (node->left == nullptr) {
        return 1;
    }
    return 1 + check_tree(node->left) + check_tree(node->right);
}

static void free_tree(Node *node) {
    if (node->left != nullptr) {
        free_tree(node->left);
        free_tree(node->right);
    }
    delete node;
}

int main(int argc, char **argv) {
    constexpr int min_depth = 4;
    int max_depth = 18;
    if (argc > 1) {
        max_depth = std::atoi(argv[1]);
    }
    if (max_depth < min_depth + 2) {
        max_depth = min_depth + 2;
    }

    int stretch_depth = max_depth + 1;
    Node *stretch_tree = make_tree(stretch_depth);
    std::cout << check_tree(stretch_tree) << '\n';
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
        std::cout << check << '\n';
    }

    std::cout << check_tree(long_lived) << '\n';
    free_tree(long_lived);
    return 0;
}
