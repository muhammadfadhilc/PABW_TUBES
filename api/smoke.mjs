import assert from 'node:assert/strict'
import {randomUUID} from 'node:crypto'
const base='http://127.0.0.1:8000/api/'
async function call(path,body,token=''){
 let method=body?'POST':'GET'
 if(path==='reports' && body?.id){path+='/'+body.id;method=body.action==='Hapus'?'DELETE':'PATCH'}
 const r=await fetch(base+path,{method,headers:{Accept:'application/json','Content-Type':'application/json',Authorization:'Bearer '+token},body:JSON.stringify(body)})
 const result=await r.json()
 if(!r.ok)throw Error(r.status+' '+JSON.stringify(result))
 return result
}
const user={name:'Uji Lokal',email:randomUUID()+'@example.com',password:randomUUID()}
await call('register',user)
const {token}=await call('login',user)
const {id}=await call('reports',{action:'Kirim',category:'Kerusakan jalan',address:'Citeureup',landmark:'Contoh',description:'Jalan berlubang',lat:-6.98,lng:107.62,photo:'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aZ5kAAAAASUVORK5CYII='},token)
const p=(await call('reports',undefined,token)).reports.find(x=>x.id==id)
assert.equal(p.status,'Diajukan')
await assert.rejects(call('reports',{action:'Verifikasi',id,version:p.version,note:'uji'},token),/diizinkan/)
await call('reports',{action:'Hapus',id,version:p.version},token)
await call('logout',{},token)
await assert.rejects(call('reports',undefined,token),/^Error: 401/)
console.log('Uji warga berhasil')
