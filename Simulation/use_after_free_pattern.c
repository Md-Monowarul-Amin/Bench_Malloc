// tcache_poison_test.c
// This is what your trie ACTUALLY detects
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

int main() {
    printf("=== Tcache Next-Pointer Corruption Test ===\n\n");
    
    /* Step 1 — allocate two same-size chunks */
    void *p1 = malloc(64);
    void *p2 = malloc(64);
    printf("[1] p1=%p\n", p1);
    printf("[1] p2=%p\n", p2);
    
    /* Step 2 — free both into tcache */
    /* tcache list: p2 -> p1 -> NULL */
    free(p1);
    free(p2);
    printf("[2] Both freed into tcache\n");
    printf("[2] tcache list: p2 -> p1 -> NULL\n");
    
    /* Step 3 — corrupt tcache next pointer */
    /* p2 is at head of tcache, its next points to p1 */
    /* overwrite next pointer with invalid address */
    printf("[3] Corrupting tcache next pointer...\n");
    uint64_t *corrupt = (uint64_t *)p2;
    corrupt[0] = 0x000055500000c3e9;  /* corrupt next ptr */
    printf("[3] next pointer overwritten with 0xdeadbeefdeadbeef\n");
    
    /* Step 4 — malloc triggers trie check on corrupted next */
    printf("[4] Calling malloc — trie should detect corruption...\n");
    void *p3 = malloc(64);  /* gets p2, trie checks p2->next */
    printf("[4] Got p3=%p\n", p3);
    
    /* Step 5 — next malloc uses corrupted next pointer */
    /* trie_lookup_address(0xdeadbeefdeadbeef) should return 0 */
    /* malloc_printerr should fire here */
    printf("[5] Calling malloc again — should trigger trie error...\n");
    void *p4 = malloc(64);  /* trie detects 0xdeadbeef is not valid */
    printf("[6] Should NOT reach here — attack succeeded\n");
    
    return 0;
}
