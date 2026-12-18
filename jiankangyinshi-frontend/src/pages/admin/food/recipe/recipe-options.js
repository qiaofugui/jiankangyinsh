export const mealTypes = [
  { value: 'breakfast', label: '早餐' },
  { value: 'lunch', label: '午餐' },
  { value: 'dinner', label: '晚餐' },
  { value: 'snack', label: '加餐' },
]

export const recipeStatuses = new Map([
  [0, { label: '正常', type: 'success' }],
  [1, { label: '禁用', type: 'danger' }],
])

export const ingredientUnits = [
  { value: 'g', label: '克（G）' },
  { value: 'kg', label: '千克（KG）' },
  { value: 'ml', label: '毫升（ML）' },
  { value: '个', label: '个' },
  { value: '份', label: '份' },
]
