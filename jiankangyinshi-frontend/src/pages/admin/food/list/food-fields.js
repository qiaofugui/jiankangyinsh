export const nutrientFields = [
  { key: 'calories', label: '热量', unit: 'KCAL', minWidth: 120 },
  { key: 'protein', label: '蛋白质', unit: 'G', minWidth: 112 },
  { key: 'fat', label: '脂肪', unit: 'G', minWidth: 104 },
  { key: 'carbohydrate', label: '碳水', unit: 'G', minWidth: 112 },
]

const nutrientFormatter = new Intl.NumberFormat('zh-CN', { maximumFractionDigits: 2 })

export function formatNutrient(value) {
  if (value === null || value === undefined || String(value).trim() === '')
    return '—'

  const amount = Number(value)
  return Number.isFinite(amount) ? nutrientFormatter.format(amount) : '—'
}
