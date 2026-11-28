<template>
  <div class="source-note absolute bottom-3 left-6">
    <slot />
  </div>
</template>

<style scoped>
.source-note {
  font-weight: 300;
  font-size: 0.7rem;
  line-height: 1.3;
  opacity: 0.7;
  margin-right: 200px;
}

.source-note :slotted(p) {
  margin: 0;
}

.source-note :slotted(a) {
  color: inherit;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.source-note :slotted(a:hover) {
  opacity: 0.7;
}
</style>
