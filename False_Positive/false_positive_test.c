// normal_program.c
// Run this to show your system does NOT
// produce false positives on normal code
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main() {
    /* normal allocation patterns */
    
    /* pattern 1 — simple alloc/free */
    void *p = malloc(64);
    free(p);
    
    /* pattern 2 — realloc */
    void *q = malloc(64);
    q = realloc(q, 128);
    free(q);
    
    /* pattern 3 — many allocs */
    void *ptrs[100];
    for (int i = 0; i < 100; i++)
        ptrs[i] = malloc(64);
    for (int i = 0; i < 100; i++)
        free(ptrs[i]);
    
    /* pattern 4 — linked list */
    typedef struct node { struct node *next; int val; } node_t;
    node_t *head = NULL;
    for (int i = 0; i < 50; i++) {
        node_t *n = malloc(sizeof(node_t));
        n->val = i;
        n->next = head;
        head = n;
    }
    while (head) {
        node_t *tmp = head->next;
        free(head);
        head = tmp;
    }
    
    printf("All normal patterns completed — no false positives\n");
    return 0;
}
