<script setup>
import { RefreshRight } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, nextTick, reactive, shallowRef, useTemplateRef, watch } from 'vue'
import { addFoodRecipeApi, updateFoodRecipeApi } from '~/apis/food-recipe'
import FoodImageUpload from '../list/FoodImageUpload.vue'
import { mealTypes, recipeStatuses } from './recipe-options'
import RecipeIngredientsEditor from './RecipeIngredientsEditor.vue'
import { useRecipeDetail } from './useRecipeDetail'

const props = defineProps({ recipe: { type: Object, default: null } })
const emit = defineEmits(['saved'])
const visible = defineModel({ type: Boolean, required: true })

function createDraft() {
  return {
    recipeName: '',
    mealType: '',
    suitableCrowd: '',
    cookingSteps: '',
    image: '',
    description: '',
    status: 0,
    items: [],
  }
}

const form = reactive(createDraft())
const formRef = useTemplateRef('formRef')
const saving = shallowRef(false)
const uploading = shallowRef(false)
const { detail, loading, failed, retry } = useRecipeDetail(visible, () => props.recipe?.id)
const cannotSave = computed(() => Boolean(saving.value || uploading.value || loading.value || failed.value || (props.recipe && !detail.value)))
const rules = {
  recipeName: [{ required: true, whitespace: true, message: '请输入食谱名称', trigger: 'blur' }],
  mealType: [{ required: true, message: '请选择餐次类型', trigger: 'change' }],
}

watch([visible, detail], async ([open, recipe]) => {
  if (!open)
    return

  Object.assign(form, createDraft())
  if (recipe) {
    for (const key of ['recipeName', 'mealType', 'suitableCrowd', 'cookingSteps', 'image', 'description', 'status'])
      form[key] = recipe[key] ?? form[key]

    form.items = recipe.items.map((item, index) => ({
      rowKey: `saved-${index}`,
      foodId: item.foodId,
      foodName: item.foodName || `食材 ${item.foodId}`,
      amount: item.amount == null ? undefined : Number(item.amount),
      unit: item.unit || '',
    }))
  }
  uploading.value = false
  await nextTick()
  formRef.value?.clearValidate()
})

async function save() {
  if (cannotSave.value || !formRef.value)
    return

  saving.value = true

  try {
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid)
      return

    const data = {
      ...form,
      items: form.items.map(({ foodId, amount, unit }) => ({ foodId, amount, unit })),
    }
    for (const key of ['recipeName', 'suitableCrowd', 'cookingSteps', 'image', 'description'])
      data[key] = data[key].trim()

    if (props.recipe)
      await updateFoodRecipeApi({ ...data, id: props.recipe.id })
    else
      await addFoodRecipeApi(data)
    visible.value = false
    ElMessage.success(props.recipe ? '食谱修改成功' : '食谱新增成功')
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
    :title="recipe ? '编辑食谱' : '新增食谱'"
    width="min(880px, calc(100% - 32px))"
    top="5vh"
    append-to-body
    destroy-on-close
    :close-on-click-modal="false"
    :close-on-press-escape="!saving"
    :show-close="!saving"
  >
    <div v-loading="loading" class="max-h-[68vh] min-h-48 overflow-y-auto px-1" :aria-busy="loading" element-loading-text="正在加载食谱详情">
      <div v-if="failed" class="grid min-h-48 content-center justify-items-center gap-3">
        <p class="m-0" role="alert">
          食谱详情加载失败，请重试后编辑
        </p>
        <ElButton :icon="RefreshRight" @click="retry">
          重新加载
        </ElButton>
      </div>
      <ElForm
        v-else-if="!loading && (!recipe || detail)"
        id="food-recipe-form"
        ref="formRef"
        :model="form"
        :rules="rules"
        :disabled="saving"
        label-position="top"
        class="grid grid-cols-1 gap-x-5 sm:grid-cols-2"
        novalidate
        scroll-to-error
        @submit.prevent="save"
      >
        <ElFormItem label="食谱名称" prop="recipeName">
          <ElInput v-model.trim="form.recipeName" placeholder="请输入食谱名称" maxlength="100" show-word-limit />
        </ElFormItem>
        <ElFormItem label="餐次类型" prop="mealType">
          <ElSelect v-model="form.mealType" placeholder="请选择餐次类型" class="w-full">
            <ElOption v-for="meal in mealTypes" :key="meal.value" :label="meal.label" :value="meal.value" />
          </ElSelect>
        </ElFormItem>
        <ElFormItem label="适合人群" prop="suitableCrowd">
          <ElInput v-model.trim="form.suitableCrowd" placeholder="如：上班族、健身人群" maxlength="255" show-word-limit />
        </ElFormItem>
        <ElFormItem label="食谱图片" prop="image" class="sm:col-span-2">
          <FoodImageUpload v-if="visible" v-model="form.image" v-model:uploading="uploading" alt="食谱图片预览" :disabled="saving" />
        </ElFormItem>

        <RecipeIngredientsEditor v-if="visible" v-model="form.items" :disabled="saving" class="sm:col-span-2" />

        <ElFormItem label="烹饪步骤" prop="cookingSteps" class="sm:col-span-2">
          <ElInput v-model.trim="form.cookingSteps" type="textarea" :rows="4" placeholder="请按顺序描述食材处理、烹饪和装盘步骤，可换行填写" />
        </ElFormItem>
        <ElFormItem label="食谱描述" prop="description" class="sm:col-span-2">
          <ElInput v-model.trim="form.description" type="textarea" :rows="2" placeholder="请输入食谱特点或营养搭配说明" />
        </ElFormItem>
        <ElFormItem label="状态" prop="status" class="sm:col-span-2 mb-2!">
          <ElRadioGroup v-model="form.status">
            <ElRadio v-for="[value, status] in recipeStatuses" :key="value" :value="value">
              {{ status.label }}
            </ElRadio>
          </ElRadioGroup>
        </ElFormItem>
      </ElForm>
    </div>
    <template #footer>
      <ElButton :disabled="saving" @click="visible = false">
        取消
      </ElButton>
      <ElButton type="primary" native-type="submit" form="food-recipe-form" :loading="saving" :disabled="cannotSave">
        {{ uploading ? '图片上传中' : '保存' }}
      </ElButton>
    </template>
  </ElDialog>
</template>
