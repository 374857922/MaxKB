<script setup lang="ts">
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useStore } from '@/stores'
import { MsgSuccess, MsgWarning } from '@/utils/message'

defineOptions({ name: 'HermesManagementView' })

const { t } = useI18n({ useScope: 'global' })
const { auth } = useStore()

const STORAGE_KEY = 'maxkb_hermes_console_url'

function getDefaultConsoleUrl() {
  const envUrl = (import.meta.env.VITE_HERMES_CONSOLE_URL as string | undefined)?.trim()
  if (envUrl) return envUrl
  return `${window.location.protocol}//${window.location.hostname}:8096/`
}

const defaultConsoleUrl = getDefaultConsoleUrl()
const savedUrl = localStorage.getItem(STORAGE_KEY)?.trim()
const consoleUrl = ref(savedUrl || defaultConsoleUrl)
const iframeKey = ref(0)
const isLoading = ref(true)

const configDialogVisible = ref(false)
const draftUrl = ref(consoleUrl.value)

const normalizedConsoleUrl = computed(() => {
  const raw = consoleUrl.value.trim()
  if (!raw) return defaultConsoleUrl
  return /^https?:\/\//i.test(raw) ? raw : `http://${raw}`
})

const iframeSrc = computed(() => {
  const base = normalizedConsoleUrl.value
  const ssoHash = auth.token ? `#sso=${encodeURIComponent(auth.token)}` : ''
  try {
    const u = new URL(base)
    u.searchParams.set('embed', '1')
    u.hash = ssoHash
    return u.toString()
  } catch {
    const sep = base.includes('?') ? '&' : '?'
    return `${base}${sep}embed=1${ssoHash}`
  }
})

function handleIframeLoad() {
  isLoading.value = false
}

function handleRefresh() {
  isLoading.value = true
  iframeKey.value += 1
}

function handleOpenNewTab() {
  window.open(normalizedConsoleUrl.value, '_blank', 'noopener,noreferrer')
}

function openConfigDialog() {
  draftUrl.value = consoleUrl.value
  configDialogVisible.value = true
}

function saveConsoleUrl() {
  const next = draftUrl.value.trim()
  if (!next) {
    MsgWarning(t('hermes.urlRequired'))
    return
  }
  const normalized = /^https?:\/\//i.test(next) ? next : `http://${next}`
  consoleUrl.value = normalized
  localStorage.setItem(STORAGE_KEY, normalized)
  configDialogVisible.value = false
  handleRefresh()
  MsgSuccess(t('hermes.saved'))
}

function resetConsoleUrl() {
  draftUrl.value = defaultConsoleUrl
  consoleUrl.value = defaultConsoleUrl
  localStorage.removeItem(STORAGE_KEY)
  configDialogVisible.value = false
  handleRefresh()
  MsgSuccess(t('hermes.resetDone'))
}
</script>

<template>
  <div class="flex-column h-full w-full overflow-hidden bg-white">
    <div
      class="flex-between shrink-0 border-b border-N300 px-5 py-3 gap-4"
      style="background: rgba(255, 255, 255, 0.82); backdrop-filter: blur(20px) saturate(1.4)"
    >
      <div class="flex-align-center gap-3 min-w-0 flex-1">
        <h4 class="m-0 shrink-0 font-semibold text-N900" style="white-space: nowrap; letter-spacing: -0.015em">
          {{ t('hermes.headerTitle') }}
        </h4>
        <span
          class="shrink-0"
          style="
            display: inline-flex;
            align-items: center;
            padding: 3px 10px;
            border-radius: 999px;
            background: rgba(52, 199, 89, 0.14);
            color: #157432;
            font-size: 12px;
            line-height: 18px;
            font-weight: 500;
            white-space: nowrap;
            flex-shrink: 0;
          "
        >
          {{ t('hermes.badge') }}
        </span>
        <span class="truncate text-sm text-N500 min-w-0" :title="normalizedConsoleUrl">
          {{ normalizedConsoleUrl }}
        </span>
      </div>

      <div class="flex-align-center gap-2 shrink-0">
        <el-button plain @click="handleRefresh">
          {{ t('hermes.refresh') }}
        </el-button>
        <el-button plain @click="openConfigDialog">
          {{ t('hermes.configure') }}
        </el-button>
        <el-button type="primary" @click="handleOpenNewTab">
          {{ t('hermes.openNewTab') }}
        </el-button>
      </div>
    </div>

    <div v-loading="isLoading" class="relative min-h-0 flex-1 w-full bg-N100">
      <iframe
        :key="iframeKey"
        :src="iframeSrc"
        :title="t('hermes.headerTitle')"
        class="h-full w-full border-0 block bg-N100"
        allow="clipboard-read; clipboard-write"
        @load="handleIframeLoad"
      />
    </div>

    <MkDialog v-model="configDialogVisible" :title="t('hermes.dialogTitle')" :width="560">
      <template #subtitle>
        {{ t('hermes.badge') }}
      </template>

      <el-form label-position="top" require-asterisk-position="right" @submit.prevent="saveConsoleUrl">
        <el-form-item :label="t('hermes.urlLabel')" required>
          <el-input v-model="draftUrl" :placeholder="defaultConsoleUrl" clearable />
        </el-form-item>

        <div class="rounded-md border border-N300 bg-N100 px-4 py-3 text-sm leading-5 text-N600">
          <div>{{ t('hermes.urlHint') }}</div>
          <div class="mt-2 text-N500">
            {{ defaultConsoleUrl }}
          </div>
        </div>
      </el-form>

      <template #footer>
        <div class="flex-between w-full">
          <el-button text type="primary" @click="resetConsoleUrl">{{ t('hermes.resetDefault') }}</el-button>
          <div class="flex-align-center gap-2">
            <el-button plain @click="configDialogVisible = false">{{ t('common.actions.cancel') }}</el-button>
            <el-button type="primary" @click="saveConsoleUrl">{{ t('common.actions.save') }}</el-button>
          </div>
        </div>
      </template>
    </MkDialog>
  </div>
</template>
