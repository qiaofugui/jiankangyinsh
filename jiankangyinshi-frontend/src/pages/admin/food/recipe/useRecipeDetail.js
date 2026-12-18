import { readonly, shallowRef, toValue, watch } from 'vue'
import { getFoodRecipeApi } from '~/apis/food-recipe'

/**
 * @param {import('vue').MaybeRefOrGetter<boolean>} visible
 * @param {import('vue').MaybeRefOrGetter<string | number | null | undefined>} recipeId
 */
export function useRecipeDetail(visible, recipeId) {
  const detail = shallowRef(null)
  const loading = shallowRef(false)
  const failed = shallowRef(false)
  const loadAttempt = shallowRef(0)

  watch([() => toValue(visible), () => toValue(recipeId), loadAttempt], async ([open, id], _, onCleanup) => {
    detail.value = null
    loading.value = false
    failed.value = false
    if (!open || id == null)
      return

    const controller = new AbortController()
    const { signal } = controller
    onCleanup(() => controller.abort())
    loading.value = true

    try {
      const recipe = await getFoodRecipeApi(id, signal)
      if (signal.aborted)
        return
      if (!recipe || recipe.id == null || typeof recipe.recipeName !== 'string' || !Array.isArray(recipe.items))
        throw new TypeError('食谱详情响应格式异常')
      detail.value = recipe
    }
    catch {
      if (!signal.aborted)
        failed.value = true
    }
    finally {
      if (!signal.aborted)
        loading.value = false
    }
  }, { immediate: true })

  function retry() {
    loadAttempt.value++
  }

  return { detail: readonly(detail), loading: readonly(loading), failed: readonly(failed), retry }
}
