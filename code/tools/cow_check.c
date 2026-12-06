/* Temporary boot-time tests: real PMM/PTEs, no production test hooks. */
#include <pmm.h>
#include <vmm.h>
#include <string.h>
#include <stdio.h>
#include <error.h>

static const struct pmm_manager *real_pmm;
static int budget;
static struct Page *limited_alloc(size_t n) {
    if (budget == 0) return NULL;
    budget--;
    return real_pmm->alloc_pages(n);
}
static struct mm_struct *new_mm(void) {
    struct mm_struct *mm = mm_create();
    assert(mm != NULL);
    struct Page *root = alloc_page();
    assert(root != NULL);
    mm->pgdir = page2kva(root);
    memset(mm->pgdir, 0, PGSIZE);
    assert(mm_map(mm, UTEXT, 2 * PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
    assert(mm_map(mm, UTEXT + 2 * PGSIZE, PGSIZE, VM_READ | VM_EXEC, NULL) == 0);
    return mm;
}
static void drop_mm(struct mm_struct *mm) {
    exit_mmap(mm);
    free_page(kva2page(mm->pgdir));
    mm_destroy(mm);
}
void cow_check(void) {
    size_t initial = nr_free_pages();
    struct mm_struct *parent = new_mm(), *child = new_mm();
    struct Page *data = pgdir_alloc_page(parent->pgdir, UTEXT, PTE_U | PTE_R | PTE_W);
    struct Page *ro = pgdir_alloc_page(parent->pgdir, UTEXT + 2*PGSIZE, PTE_U | PTE_R | PTE_X);
    assert(data && ro);
    memset(page2kva(data), 0x35, PGSIZE);
    assert(copy_range(child->pgdir, parent->pgdir, UTEXT, UTEXT+3*PGSIZE, 1) == 0);
    assert(page_ref(data) == 2 && page_ref(ro) == 2);
    pte_t *pp = get_pte(parent->pgdir, UTEXT, 0);
    pte_t *cp = get_pte(child->pgdir, UTEXT, 0);
    assert((*pp & PTE_COW) && !(*pp & PTE_W));
    assert((*cp & PTE_COW) && !(*cp & PTE_W));
    assert(!( *get_pte(child->pgdir, UTEXT+2*PGSIZE, 0) & PTE_COW));
    assert(get_page(child->pgdir, UTEXT+PGSIZE, NULL) == NULL);
    cprintf("[COW kernel] shared PPN/refcount, read-only distinction, sparse fork: PASS\n");

    real_pmm = pmm_manager;
    struct pmm_manager limited = *real_pmm;
    limited.alloc_pages = limited_alloc;
    pte_t original = *cp;
    size_t before = nr_free_pages();
    budget = 0; pmm_manager = &limited;
    int ret = cow_resolve(child, UTEXT);
    pmm_manager = real_pmm;
    assert(ret == -E_NO_MEM && *cp == original && page_ref(data) == 2);
    assert(nr_free_pages() == before);
    char marker = 'M';
    budget = 0; pmm_manager = &limited;
    bool copied = copy_to_user(child, (void *)UTEXT, &marker, 1);
    pmm_manager = real_pmm;
    assert(!copied && *cp == original && page_ref(data) == 2);
    assert(*(char *)page2kva(data) == 0x35);
    assert(cow_resolve(child, UTEXT) == 0);
    struct Page *private = pte2page(*cp);
    assert(private != data && page_ref(data) == 1 && page_ref(private) == 1);
    assert(memcmp(page2kva(private), page2kva(data), PGSIZE) == 0);
    assert((*cp & PTE_W) && !(*cp & PTE_COW));
    before = nr_free_pages();
    budget = 0; pmm_manager = &limited;
    ret = cow_resolve(parent, UTEXT);
    pmm_manager = real_pmm;
    assert(ret == 0 && pte2page(*pp) == data && nr_free_pages() == before);
    cprintf("[COW kernel] copy OOM atomicity, full-page copy, ref=1 no allocation: PASS\n");

    assert(cow_resolve(child, UTEXT+2*PGSIZE) == -E_INVAL);
    pte_t *readonly = get_pte(child->pgdir, UTEXT+2*PGSIZE, 0);
    *readonly |= PTE_COW;
    assert(cow_resolve(child, UTEXT+2*PGSIZE) == -E_INVAL);
    *readonly &= ~PTE_COW;
    char ch = 'X';
    assert(!copy_to_user(child, (void *)(UTEXT+2*PGSIZE), &ch, 1));
    assert(do_pgfault(child, CAUSE_STORE_PAGE_FAULT, UTEXT+2*PGSIZE) == -E_INVAL);
    cprintf("[COW kernel] read-only VMA rejects fault and kernel copyout: PASS\n");

    // Model a buggy kernel retaining a direct alias to a shared page.
    struct mm_struct *sibling = new_mm();
    assert(copy_range(sibling->pgdir, parent->pgdir, UTEXT, UTEXT+PGSIZE, 1) == 0);
    char *stale_alias = page2kva(data);
    char saved = stale_alias[0];
    stale_alias[0] = 'B';
    assert(*(char *)page2kva(get_page(sibling->pgdir, UTEXT, NULL)) == 'B');
    stale_alias[0] = saved;
    assert(copy_to_user(sibling, (void *)UTEXT, &ch, 1));
    assert(stale_alias[0] == saved);
    assert(*(char *)page2kva(get_page(sibling->pgdir, UTEXT, NULL)) == 'X');
    assert(copy_to_user(sibling, (void *)(UTEXT+PGSIZE-1), "YZ", 2));
    assert(*(char *)page2kva(data) == saved);
    cprintf("[COW kernel] unsafe-alias model reproduced; fixed copyout and cross-page write: PASS\n");
    drop_mm(sibling);

    struct mm_struct *partial = new_mm();
    before = nr_free_pages();
    budget = 1; pmm_manager = &limited;
    ret = copy_range(partial->pgdir, parent->pgdir, UTEXT, UTEXT+PGSIZE, 1);
    pmm_manager = real_pmm;
    assert(ret == -E_NO_MEM && nr_free_pages() == before);
    assert(page_ref(data) == 1);
    drop_mm(partial);

    uintptr_t distant = UTEXT + PTSIZE;
    assert(mm_map(parent, distant, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
    assert(pgdir_alloc_page(parent->pgdir, distant, PTE_U | PTE_R | PTE_W));
    before = nr_free_pages();
    struct mm_struct *failed = new_mm();
    assert(mm_map(failed, distant, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
    budget = 2; pmm_manager = &limited;
    ret = copy_range(failed->pgdir, parent->pgdir, UTEXT, distant+PGSIZE, 1);
    pmm_manager = real_pmm;
    assert(ret == -E_NO_MEM && page_ref(data) == 2);
    // Same cleanup contract used by copy_mm after a partially successful fork.
    drop_mm(failed);
    assert(page_ref(data) == 1 && nr_free_pages() == before);
    drop_mm(child); drop_mm(parent);
    assert(nr_free_pages() == initial);
    cprintf("[COW kernel] page-table OOM and complete teardown accounting: PASS\n");
}
