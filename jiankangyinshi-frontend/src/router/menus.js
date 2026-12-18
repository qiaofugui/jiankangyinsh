const pages = import.meta.glob('../pages/{admin,user}/**/*.vue')

// 两端共用数据库菜单，用户端页面的路径与组件名有这些差异。
const userPagePaths = new Map([
  ['/dashboard', '/home'],
  ['/food/list', '/food'],
  ['/food/recipe', '/recipe'],
  ['/recommend/ai', '/recommend'],
  ['/recommend/record', '/history'],
])

export function buildMenuItems(menus, area) {
  const registeredPaths = new Set()

  function build(nodes) {
    const items = []

    for (const menu of [...nodes].sort((a, b) => a.sort - b.sort)) {
      if (menu.status !== 0 || menu.visible !== 0 || !/^\/[\w-]+(?:\/[\w-]+)*$/.test(menu.path))
        continue

      const item = { title: menu.menuName, icon: menu.icon }

      if (menu.menuType === 'M') {
        const children = build(menu.children ?? [])
        if (!children.length)
          continue

        const index = `/${area}${menu.path}`
        if (area === 'user' || registeredPaths.has(index)) {
          items.push(...children)
        }
        else {
          registeredPaths.add(index)
          items.push({ ...item, index, children })
        }
        continue
      }

      if (menu.menuType !== 'C' || !menu.component)
        continue

      const userPath = area === 'user' ? userPagePaths.get(menu.path) : undefined
      const componentPath = userPath ? `${userPath.slice(1)}/index` : menu.component
      const component = pages[`../pages/${area}/${componentPath}.vue`]
      const index = `/${area}${userPath ?? menu.path}`
      if (!component || registeredPaths.has(index))
        continue

      registeredPaths.add(index)
      items.push({ ...item, index, component })
    }

    return items
  }

  return build(menus)
}

export function firstMenuPage(items) {
  const first = items[0]
  return first?.children ? firstMenuPage(first.children) : first?.index
}
