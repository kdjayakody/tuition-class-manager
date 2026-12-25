<template>
  <q-banner
    v-if="!isSupabaseConfigured"
    class="supabase-setup-banner text-white"
    dense
    rounded
  >
    <template #avatar>
      <q-icon name="settings" color="white" />
    </template>
    <div class="text-weight-medium">Supabase is not configured</div>
    <div class="text-caption">
      This demo can show the public pages, but login and dashboard data need a Supabase project.
      Copy <code>.env.example</code> to <code>.env</code>, set
      <code>VITE_SUPABASE_URL</code> and <code>VITE_SUPABASE_ANON_KEY</code>, then restart or rebuild.
    </div>
  </q-banner>
</template>

<script setup>
import { isSupabaseConfigured } from 'boot/supabase'
</script>

<style scoped>
.supabase-setup-banner {
  background: #1f2937;
  border: 1px solid rgba(255, 255, 255, 0.12);
  margin: 0;
}
code {
  font-size: 0.85em;
}
</style>
