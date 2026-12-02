#import <Foundation/Foundation.h>
#import <sys/sysctl.h>
#import <mach/mach.h>
#import <mach-o/dyld.h>
#import <string.h>
#import "fishhook.h"

static BOOL should_hide_image(const char *name) {
  if (!name) return NO;
  const char *keys[] = {
    "LiappBypass", "nerdsakura", "Substrate", "substrate",
    "libhooker", "ellekit", "substitute", "TweakInject",
    "frida", "Frida", "gadget", "h5gg", "H5GG", "h5frida",
    "cycript", "FLEX", "Cydia", "sslkill", NULL
  };
  for (int i = 0; keys[i]; i++) {
    if (strstr(name, keys[i])) return YES;
  }
  return NO;
}

static uint32_t (*orig_dyld_image_count)(void);
static const char *(*orig_dyld_get_image_name)(uint32_t);
static const struct mach_header *(*orig_dyld_get_image_header)(uint32_t);
static intptr_t (*orig_dyld_get_image_vmaddr_slide)(uint32_t);
static int (*orig_sysctlbyname)(const char *, void *, size_t *, void *, size_t);
static kern_return_t (*orig_task_threads)(task_t, thread_act_array_t *, mach_msg_type_number_t *);
static void (*orig_abort)(void);

static uint32_t map_visible_index(uint32_t visibleIndex) {
  uint32_t realCount = orig_dyld_image_count();
  uint32_t seen = 0;
  for (uint32_t i = 0; i < realCount; i++) {
    if (should_hide_image(orig_dyld_get_image_name(i))) continue;
    if (seen == visibleIndex) return i;
    seen++;
  }
  return realCount;
}

static uint32_t hooked_dyld_image_count(void) {
  uint32_t realCount = orig_dyld_image_count(), c = 0;
  for (uint32_t i = 0; i < realCount; i++)
    if (!should_hide_image(orig_dyld_get_image_name(i))) c++;
  return c;
}
static const char *hooked_dyld_get_image_name(uint32_t i) {
  return orig_dyld_get_image_name(map_visible_index(i));
}
static const struct mach_header *hooked_dyld_get_image_header(uint32_t i) {
  return orig_dyld_get_image_header(map_visible_index(i));
}
static intptr_t hooked_dyld_get_image_vmaddr_slide(uint32_t i) {
  return orig_dyld_get_image_vmaddr_slide(map_visible_index(i));
}
static int hooked_sysctlbyname(const char *name, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
  int ret = orig_sysctlbyname(name, oldp, oldlenp, newp, newlen);
  if (ret == 0 && name && oldp && oldlenp && strncmp(name, "kern.proc", 9) == 0 &&
      *oldlenp >= sizeof(struct kinfo_proc)) {
    ((struct kinfo_proc *)oldp)->kp_proc.p_flag &= ~P_TRACED;
  }
  return ret;
}
static kern_return_t hooked_task_threads(task_t t, thread_act_array_t *th, mach_msg_type_number_t *c) {
  return orig_task_threads(t, th, c);
}
static void hooked_abort(void) { NSLog(@"[LiappBypass] abort blocked"); }

__attribute__((constructor))
static void LiappBypassInit(void) {
  struct rebinding rebs[] = {
    {"_dyld_image_count", (void *)hooked_dyld_image_count, (void **)&orig_dyld_image_count},
    {"_dyld_get_image_name", (void *)hooked_dyld_get_image_name, (void **)&orig_dyld_get_image_name},
    {"_dyld_get_image_header", (void *)hooked_dyld_get_image_header, (void **)&orig_dyld_get_image_header},
    {"_dyld_get_image_vmaddr_slide", (void *)hooked_dyld_get_image_vmaddr_slide, (void **)&orig_dyld_get_image_vmaddr_slide},
    {"sysctlbyname", (void *)hooked_sysctlbyname, (void **)&orig_sysctlbyname},
    {"task_threads", (void *)hooked_task_threads, (void **)&orig_task_threads},
    {"abort", (void *)hooked_abort, (void **)&orig_abort},
  };
  rebind_symbols(rebs, sizeof(rebs)/sizeof(rebs[0]));
  NSLog(@"[LiappBypass] hooks installed");
}
