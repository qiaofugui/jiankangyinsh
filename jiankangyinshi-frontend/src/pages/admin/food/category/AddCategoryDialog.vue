<script setup>
import { ElMessage } from 'element-plus'
import { reactive, shallowRef, useTemplateRef, watch } from 'vue'
import { addFoodCategoryApi, updateFoodCategoryApi } from '~/apis/food-category'

const props = defineProps({
  parent: { type: Object, default: null },
  category: { type: Object, default: null },
  statuses: { type: Map, required: true },
})

const emit = defineEmits(['saved'])
const visible = defineModel({ type: Boolean, required: true })

const defaults = { categoryName: '', sort: 0, description: '', status: 0 }
const form = reactive({ ...defaults })
const formRef = useTemplateRef('formRef')
const saving = shallowRef(false)
const rules = {
  categoryName: [{ required: true, whitespace: true, message: '请输入分类名称', trigger: 'blur' }],
}

watch(visible, (open) => {
  if (!open)
    return

  const { category } = props
  Object.assign(form, category
    ? {
        categoryName: category.categoryName,
        sort: category.sort ?? 0,
        description: category.description ?? '',
        status: category.status ?? 0,
      }
    : defaults)
})

async function save() {
  if (saving.value || !formRef.value)
    return

  saving.value = true

  try {
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid)
      return

    const { category, parent } = props
    const { categoryName, sort, description, status } = form
    const categoryData = {
      categoryName,
      sort: sort ?? 0,
      status,
    }

    if (category) {
      await updateFoodCategoryApi({ ...categoryData, id: category.id, parentId: category.parentId ?? 0, description })
    }
    else {
      await addFoodCategoryApi({ ...categoryData, parentId: parent?.id ?? 0, description: description || null })
    }

    visible.value = false
    ElMessage.success(category ? '分类编辑成功' : parent ? '子分类新增成功' : '分类新增成功')
    emit('saved')
  }
  catch {
    // The request interceptor displays the error and the form stays open for retry.
  }
  finally {
    saving.value = false
  }
}
</script>

<template>
  <ElDialog
    v-model="visible"
    :title="category ? '编辑分类' : parent ? '新增子级' : '新增分类'"
    width="min(640px, calc(100% - 32px))"
    append-to-body
    destroy-on-close
    :close-on-click-modal="false"
    :close-on-press-escape="!saving"
    :show-close="!saving"
  >
    <p v-if="parent" class="mb-5 mt-0 break-words text-sm text-[var(--ep-text-color-regular)]">
      上级分类：{{ parent.categoryName }}
    </p>
    <ElForm
      id="food-category-form"
      ref="formRef"
      :model="form"
      :rules="rules"
      :disabled="saving"
      label-width="80px"
      class="grid grid-cols-1 gap-x-4 sm:grid-cols-2"
      scroll-to-error
      @submit.prevent="save"
    >
      <ElFormItem label="分类名称" prop="categoryName">
        <ElInput v-model.trim="form.categoryName" placeholder="请输入分类名称" maxlength="50" />
      </ElFormItem>
      <ElFormItem label="排序" prop="sort">
        <ElInputNumber v-model="form.sort" :min="0" :max="2147483647" :precision="0" controls-position="right" />
      </ElFormItem>
      <ElFormItem label="描述" prop="description" class="sm:col-span-2">
        <ElInput v-model.trim="form.description" type="textarea" :rows="3" placeholder="请输入分类描述" maxlength="255" show-word-limit />
      </ElFormItem>
      <ElFormItem label="状态" prop="status" class="sm:col-span-2">
        <ElRadioGroup v-model="form.status">
          <ElRadio v-for="[value, status] in statuses" :key="value" :value="value">
            {{ status.label }}
          </ElRadio>
        </ElRadioGroup>
      </ElFormItem>
    </ElForm>
    <template #footer>
      <ElButton :disabled="saving" @click="visible = false">
        取消
      </ElButton>
      <ElButton type="primary" native-type="submit" form="food-category-form" :loading="saving">
        保存
      </ElButton>
    </template>
  </ElDialog>
</template>
