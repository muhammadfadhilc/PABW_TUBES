import assert from 'node:assert/strict'
import {apiRequest} from './src/api/client.js'
globalThis.sessionStorage={token:'simulasi'}
for(const [data,method,url] of [[undefined,'GET','reports'],[{action:'Kirim'},'POST','reports'],[{action:'Ubah',id:4},'PATCH','reports/4'],[{action:'Hapus',id:4},'DELETE','reports/4']]){
 globalThis.fetch=async (path,options)=>{
  assert.equal(options.method,method)
  assert.ok(path.endsWith('/api/'+url))
  assert.equal(options.headers.Authorization,'Bearer simulasi')
  return {ok:true,json:async()=>({ok:true})}
 }
 assert.ok((await apiRequest('reports',data)).ok)
 console.log(method,url,'OK')
}
