<script setup>
import { RefreshRight } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, nextTick, reactive, shallowRef, useTemplateRef, watch } from 'vue'
import { getFoodCategoryTreeApi } from '~/apis/food-category'
import { addFoodInfoApi, getFoodInfoApi, updateFoodInfoApi } from '~/apis/food-info'
import { nutrientFields } from './food-fields'
import FoodImageUpload from './FoodImageUpload.vue'

const props = defineProps({ food: { type: Object, default: null } })
const emit = defineEmits(['saved'])
const visible = defineModel({ type: Boolean, required: true })

const defaults = {
  foodName: '',
  categoryId: undefined,
  calories: 0,
  protein: 0,
  fat: 0,
  carbohydrate: 0,
  image: '',
  vitamin: '',
  mineral: '',
  cookingMethod: '',
  description: '',
  status: 0,
}
const form = reactive({ ...defaults })
const formRef = useTemplateRef('formRef')
const saving = shallowRef(false)
const uploading = shallowRef(false)
const loadingDetail = shallowRef(false)
const detailFailed = shallowRef(false)
const detailAttempt = shallowRef(0)
const categories = shallowRef([])
const loadingCategories = shallowRef(false)
const categoriesFailed = shallowRef(false)
const categoryAttempt = shallowRef(0)
const currentCategory = shallowRef(null)

const rules = {
  foodName: [{ required: true, whitespace: true, message: '请输入食材名称', trigger: 'blur' }],
  categoryId: [{ required: true, message: '请选择所属分类', trigger: 'change' }],
}
const categoryProps = { value: 'id', label: 'categoryName', children: 'children' }
const categoryOptions = computed(() => {
  const current = currentCategory.value
  if (!current)
    return categories.value

  function containsCategory(nodes) {
    return nodes.some(node => node.id === current.id || containsCategory(node.children ?? []))
  }
  return containsCategory(categories.value) ? categories.value : [...categories.value, current]
})
const cannotSave = computed(() => saving.value || uploading.value || loadingDetail.value || detailFailed.value || loadingCategories.value || categoriesFailed.value)

watch([visible, () => props.food?.id, detailAttempt], async ([open], _, onCleanup) => {
  if (!open)
    return

  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())

  Object.assign(form, defaults)
  currentCategory.value = null
  uploading.value = false
  detailFailed.value = false
  loadingDetail.value = Boolean(props.food)

  try {
    if (props.food) {
      const food = await getFoodInfoApi(props.food.id, signal)
      if (signal.aborted)
        return
      if (!food || food.id == null || typeof food.foodName !== 'string')
        throw new TypeError('食材详情响应格式异常')

      for (const key of Object.keys(defaults))
        form[key] = food[key] ?? defaults[key]

      if (food.categoryId != null) {
        currentCategory.value = {
          id: food.categoryId,
          categoryName: food.categoryName || `分类 ${food.categoryId}`,
          disabled: true,
        }
      }
    }
    await nextTick()
    if (!signal.aborted)
      formRef.value?.clearValidate()
  }
  catch {
    if (!signal.aborted)
      detailFailed.value = true
  }
  finally {
    if (!signal.aborted)
      loadingDetail.value = false
  }
})

watch([visible, categoryAttempt], async ([open], _, onCleanup) => {
  if (!open)
    return

  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())
  loadingCategories.value = true
  categoriesFailed.value = false

  function prepareCategories(nodes, parentDisabled = false) {
    return nodes.map(category => ({
      ...category,
      disabled: parentDisabled || category.status === 1,
      children: prepareCategories(category.children ?? [], parentDisabled || category.status === 1),
    }))
  }

  try {
    const tree = await getFoodCategoryTreeApi(signal)
    if (signal.aborted)
      return
    if (!Array.isArray(tree))
      throw new TypeError('食材分类响应格式异常')
    categories.value = prepareCategories(tree)
  }
  catch {
    if (!signal.aborted) {
      categories.value = []
      categoriesFailed.value = true
    }
  }
  finally {
    if (!signal.aborted)
      loadingCategories.value = false
  }
})

async function save() {
  if (cannotSave.value || !formRef.value)
    return

  saving.value = true

  try {
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid)
      return

    const data = { ...form }
    for (const field of nutrientFields)
      data[field.key] ??= 0
    for (const key of ['foodName', 'image', 'vitamin', 'mineral', 'cookingMethod', 'description'])
      data[key] = data[key].trim()

    if (props.food)
      await updateFoodInfoApi({ ...data, id: props.food.id })
    else
      await addFoodInfoApi(data)

    visible.value = false
    ElMessage.success(props.food ? '食材编辑成功' : '食材新增成功')
    emit('saved')
  }
  catch {
    // The request interceptor displays the error; retain the draft for retry.
  }
  finally {
    saving.value = false
  }
}
</script>

<template>
  <ElDialog
    v-model="visible"
    :title="food ? '编辑食材' : '新增食材'"
    width="min(800px, calc(100% - 32px))"
    top="6vh"
    append-to-body
    destroy-on-close
    :close-on-click-modal="false"
    :close-on-press-escape="!saving"
    :show-close="!saving"
  >
    <div v-loading="loadingDetail" class="max-h-[68vh] min-h-48 overflow-y-auto px-1" :aria-busy="loadingDetail" element-loading-text="正在加载食材信息">
      <div v-if="detailFailed" class="grid min-h-48 content-center justify-items-center gap-3">
        <p class="m-0" role="alert">
          食材信息加载失败，请重试后编辑
        </p>
        <ElButton :icon="RefreshRight" @click="detailAttempt++">
          重新加载
        </ElButton>
      </div>
      <ElForm
        v-else-if="!loadingDetail"
        id="food-info-form"
        ref="formRef"
        :model="form"
        :rules="rules"
        :disabled="saving || loadingDetail"
        label-position="top"
        class="grid grid-cols-1 gap-x-5 sm:grid-cols-2"
        scroll-to-error
        @submit.prevent="save"
      >
        <ElFormItem label="食材名称" prop="foodName">
          <ElInput v-model.trim="form.foodName" placeholder="请输入食材名称" maxlength="100" show-word-limit />
        </ElFormItem>
        <ElFormItem label="所属分类" prop="categoryId">
          <div class="w-full">
            <ElTreeSelect
              v-model="form.categoryId"
              :data="categoryOptions"
              :props="categoryProps"
              node-key="id"
              :loading="loadingCategories"
              :disabled="loadingCategories || categoriesFailed"
              placeholder="请选择所属分类"
              class="w-full"
              check-strictly
              filterable
              clearable
            />
            <div v-if="categoriesFailed" class="flex flex-wrap items-center gap-2 text-xs text-[var(--ep-color-danger)]" role="alert">
              分类加载失败
              <ElButton type="primary" link :icon="RefreshRight" :disabled="saving" @click="categoryAttempt++">
                重试
              </ElButton>
            </div>
            <p v-else-if="!loadingCategories && !categories.length" class="mb-0 mt-1 text-xs text-[var(--ep-text-color-regular)]" role="status">
              暂无分类，请先在食材分类页面新增分类
            </p>
          </div>
        </ElFormItem>

        <p class="mb-3 mt-1 text-xs text-[var(--ep-text-color-regular)] sm:col-span-2">
          以下营养成分以每 100 克食材计，支持两位小数。
        </p>
        <ElFormItem v-for="field in nutrientFields" :key="field.key" :label="`${field.label}（${field.unit}）`" :prop="field.key">
          <ElInputNumber
            v-model="form[field.key]"
            :min="0"
            :max="99999999.99"
            :precision="2"
            :step="0.01"
            controls-position="right"
            class="w-full!"
          />
        </ElFormItem>

        <ElFormItem label="图片" prop="image" class="sm:col-span-2">
          <FoodImageUpload v-if="visible" v-model="form.image" v-model:uploading="uploading" :disabled="saving || loadingDetail" />
        </ElFormItem>
        <ElFormItem label="维生素" prop="vitamin">
          <ElInput v-model.trim="form.vitamin" type="textarea" :rows="2" placeholder="如：富含维生素 A、维生素 C" maxlength="255" show-word-limit />
        </ElFormItem>
        <ElFormItem label="矿物质" prop="mineral">
          <ElInput v-model.trim="form.mineral" type="textarea" :rows="2" placeholder="如：含钙、铁、钾等矿物质" maxlength="255" show-word-limit />
        </ElFormItem>
        <ElFormItem label="烹饪方法" prop="cookingMethod">
          <ElInput v-model.trim="form.cookingMethod" type="textarea" :rows="3" placeholder="请输入推荐的烹饪方法" />
        </ElFormItem>
        <ElFormItem label="食材描述" prop="description">
          <ElInput v-model.trim="form.description" type="textarea" :rows="3" placeholder="请输入食材特点、营养价值等描述" />
        </ElFormItem>
      </ElForm>
    </div>
    <template #footer>
      <ElButton :disabled="saving" @click="visible = false">
        取消
      </ElButton>
      <ElButton type="primary" native-type="submit" form="food-info-form" :loading="saving" :disabled="cannotSave">
        {{ uploading ? '图片上传中' : '保存' }}
      </ElButton>
    </template>
  </ElDialog>
</template>
