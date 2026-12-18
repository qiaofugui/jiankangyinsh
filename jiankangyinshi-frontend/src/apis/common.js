import request from '../utils/request.js'

export function uploadFileApi(file, signal) {
  const data = new FormData()
  data.append('file', file)
  return request.post('/common/upload', data, { signal })
}
