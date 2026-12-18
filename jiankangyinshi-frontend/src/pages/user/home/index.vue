<script setup>
import { Apple, Bowl, Cpu, Dish, Document, Football, Mug } from '@element-plus/icons-vue'
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { getUserOverviewApi } from '~/apis/dashboard'
import { useAuthStore } from '~/stores/auth'

const auth = useAuthStore()
const overview = ref(null)
const failed = ref(false)
const controller = new AbortController()
const hour = new Date().getHours()
const greeting = hour < 12 ? '上午好' : hour < 18 ? '下午好' : '晚上好'
const profile = computed(() => auth.currentUser?.userInfo)
const shortcuts = [
  { path: '/user/food', icon: Dish, title: '食材浏览', detail: '查看各类食材及营养成分' },
  { path: '/user/recipe', icon: Bowl, title: '食谱推荐', detail: '精选搭配，科学营养' },
  { path: '/user/recommend', icon: Cpu, title: 'AI 推荐', detail: '通义千问为你定制' },
  { path: '/user/diet-plan', icon: Document, title: '我的饮食', detail: '管理每日饮食清单' },
]
const available = computed(() => shortcuts.filter(link => auth.menuItems.some(item => item.index === link.path)))
const stats = { todayPlanCount: '饮食清单', todayFoodCount: '食物记录', planTotal: '历史清单' }

async function loadOverview() {
  failed.value = false
  try {
    overview.value = await getUserOverviewApi(controller.signal)
  }
  catch {
    failed.value = !controller.signal.aborted
  }
}
onMounted(loadOverview)
onUnmounted(() => controller.abort())
</script>

<template>
  <main class="mx-auto max-w-6xl px-4 py-4 space-y-6">
    <section class="hero rounded-3xl px-6 py-10 text-white sm:p-12">
      <p>{{ greeting }}，{{ profile?.nickname || profile?.username }}</p>
      <h1 class="my-4 text-3xl font-serif sm:text-4xl">
        今天也要吃得健康哦
      </h1>
      <p class="text-green-100">
        探索食材、发现食谱、获取专属 AI 饮食推荐
      </p>
      <div class="mt-7 flex gap-3">
        <RouterLink v-for="link in available.filter(item => ['/user/recommend', '/user/food'].includes(item.path)).reverse()" :key="link.path" :to="link.path" class="rounded-full px-5 py-2 font-semibold no-underline" :class="link.path === '/user/food' ? 'bg-white text-green-950' : 'bg-green-700 text-white'">
          {{ link.path === '/user/food' ? '浏览食材' : link.title }}
        </RouterLink>
      </div>
    </section>
    <nav aria-label="快捷入口" class="grid grid-cols-2 gap-3 md:grid-cols-4">
      <RouterLink v-for="link in available" :key="link.path" :to="link.path" class="rounded-2xl p-5 text-inherit no-underline hover:bg-green-50">
        <el-icon :size="30" class="text-green-700" aria-hidden="true">
          <component :is="link.icon" />
        </el-icon>
        <h3 class="mb-1 mt-5">
          {{ link.title }}
        </h3>
        <small class="text-gray-600">{{ link.detail }}</small>
      </RouterLink>
    </nav>
    <div v-if="overview" class="grid gap-4 md:grid-cols-2">
      <section class="rounded-2xl p-6">
        <h2 class="text-xl font-serif">
          今日饮食概览
        </h2>
        <p><strong class="text-3xl">{{ overview.todayCalories }}</strong> kcal / {{ overview.targetCalories }} kcal</p>
        <el-progress v-if="overview.targetCalories > 0" :percentage="Math.max(0, Math.min(100, overview.todayCalories / overview.targetCalories * 100))" :show-text="false" color="#397441" />
        <div class="mt-8 flex gap-6 text-center">
          <div v-for="(label, key) in stats" :key="key">
            <strong class="block text-xl">{{ overview[key] }}</strong><small>{{ label }}</small>
          </div>
        </div>
      </section>
      <section class="rounded-2xl p-6">
        <h2 class="text-xl font-serif">
          我的状态
        </h2>
        <dl class="grid grid-cols-[1fr_auto] gap-y-5">
          <dt>今日饮食清单</dt><dd>{{ overview.todayPlanCount ? `${overview.todayPlanCount} 份` : '暂无' }}</dd>
          <dt>推荐记录</dt><dd>{{ overview.recommendCount }} 条</dd>
          <dt>健康档案</dt><dd>{{ overview.hasProfile ? '已完善' : '未完善' }}</dd>
        </dl>
        <div class="mt-7 text-sm text-gray-600">
          <p class="flex items-center gap-2">
            <el-icon aria-hidden="true">
              <Mug />
            </el-icon> 每天至少饮用 8 杯水
          </p>
          <p class="flex items-center gap-2">
            <el-icon aria-hidden="true">
              <Apple />
            </el-icon> 多吃蔬菜水果，保持膳食纤维摄入
          </p>
          <p class="flex items-center gap-2">
            <el-icon aria-hidden="true">
              <Football />
            </el-icon> 适度运动有助于新陈代谢
          </p>
        </div>
      </section>
    </div>
    <div v-else class="p-6 text-center" role="status">
      {{ failed ? '饮食概览加载失败' : '正在加载饮食概览…' }}
      <el-button v-if="failed" link @click="loadOverview">
        重试
      </el-button>
    </div>
  </main>
</template>

<style scoped>
.hero {
  background:
    repeating-linear-gradient(135deg, transparent 0 16px, #ffffff04 16px 32px),
    linear-gradient(105deg, #061309, #112e16);
}
dd {
  margin: 0;
  text-align: right;
  font-weight: 600;
}
</style>
