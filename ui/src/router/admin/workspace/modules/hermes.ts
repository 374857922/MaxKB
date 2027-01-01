import type { RouteRecordRaw } from 'vue-router'

export const hermesRoutes: RouteRecordRaw[] = [
  {
    path: 'hermes',
    name: 'workspace-hermes',
    component: () => import('@/views/hermes/index.vue'),
    meta: {
      title: 'hermes.title',
      icon: 'icon_project-settings-outlined',
      activeIcon: 'icon_project-settings-filled',
      order: 70,
      next: 'workspace-application',
    },
  },
]
