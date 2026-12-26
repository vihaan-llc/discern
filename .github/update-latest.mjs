// Keep the download channel separate from tagged documentation. No executable
// assets, private signing credentials or release-supplied scripts run here.
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { createHash, createPublicKey, verify } from 'node:crypto'
import assert from 'node:assert/strict'

const repo = 'vihaan-llc/discern'
const root = 'https://github.com/' + repo
const authority = readFileSync('keys/site-v1-public.pem')
function api(path, data) {
  const args = ['api','repos/'+repo+'/'+path]
  if (data) args.push('--input','-')
  return JSON.parse(execFileSync('gh',args,{input:data && JSON.stringify(data),maxBuffer:8*1024*1024}))
}
function validated(r) {
  const tag=r.tag_name
  if(r.draft!==false || !r.published_at || !/^v\d{1,8}\.\d{1,8}\.\d{1,8}(-preview\.\d{1,8})?$/.test(tag)) return
  const match=/<!-- (discern-linux-v1 (v[0-9.preview-]+) ([a-f0-9]{64}) ([a-f0-9]{64})) ([A-Za-z0-9+/]{512}) -->/.exec(r.body)
  if(!match || match[2]!==tag || !verify('sha256',Buffer.from(match[1]),authority,Buffer.from(match[5],'base64'))) return
  const assets=r.assets.filter(a=>a.state==='uploaded' && a.size>0)
  const vsix=assets.filter(a=>/^discern-companion-\d{1,8}\.\d{1,8}\.\d{1,8}\.vsix$/.test(a.name))
  if(vsix.length!==1) return
  const names=['discern-'+tag+'-linux-x64.tar.gz','discern-'+tag+'-public.pem','SHA256SUMS','SHA256SUMS.sig',vsix[0].name,vsix[0].name+'.sig']
  const files=names.map(name=>assets.find(a=>a.name===name))
  if(files.some(a=>!a || !/^sha256:[0-9a-f]{64}$/.test(a.digest)) || files[0].digest!=='sha256:'+match[4]) return
  return {tag_name:tag,draft:false,published_at:r.published_at,body:match[0],
    assets:files.map(({name,state,size,digest})=>({name,state,size,digest}))}
}
function order(r) {
  const [version,preview]=r.tag_name.slice(1).split('-preview.')
  return [...version.split('.').map(Number),preview===undefined?Infinity:Number(preview)]
}
const releases=api('releases?per_page=100').map(validated).filter(Boolean)
releases.sort((a,b)=>{
  const x=order(a),y=order(b)
  for(let i=0;i<x.length;i++) if(x[i]!==y[i]) return y[i]-x[i]
  return 0
})
const r=releases[0]
assert(r,'No complete endorsed release')
const tag=r.tag_name, url=root+'/releases/download/'+tag+'/'
const pem=Buffer.from(api('contents/keys/'+r.assets[1].name+'?ref='+tag).content,'base64')
const hash=b=>createHash('sha256').update(b).digest('hex')
assert.equal('sha256:'+hash(pem),r.assets[1].digest)
const pin=hash(createPublicKey(pem).export({type:'spki',format:'der'}))
assert.equal(pin,r.body.split(' ')[3])
const link=(text,i)=>'['+text+']('+url+r.assets[i].name+')'
const readme=[
  '# Discern · Latest verified release','',
  '**['+tag+']('+root+'/releases/tag/'+tag+')** · [Installation and verification]('+root+'/blob/'+tag+'/README.md#quick-start) · [All releases]('+root+'/releases)','',
  '- '+link('Linux x86-64 with bundled models',0)+' · '+link('Checksums',2)+' · '+link('Signature',3),
  '- '+link('VS Code Companion',4)+' · '+link('Signature',5),
  '- '+link('Release verification key',1),'',
  'Verify the downloads before installing. The SHA-256 fingerprint of the release public key (DER) is `'+pin+'`.','',
  'This page follows signed releases including previews. [Bookmark the release notes](https://discern-mcp.com/latest).',''
].join('\n')
const files={'README.md':readme,'release.json':JSON.stringify(r,null,2)+'\n'}
console.log('Verified',tag)
if(process.argv.includes('--check')) process.exit(0)
const branch=api('git/matching-refs/heads/latest').find(ref=>ref.ref==='refs/heads/latest')
const previous=branch?.object.sha
const tree=api('git/trees',{tree:Object.entries(files).map(([path,content])=>({path,mode:'100644',type:'blob',content}))})
if(previous && api('git/commits/'+previous).tree.sha===tree.sha) process.exit(0)
const commit=api('git/commits',{message:'Point verified downloads to '+tag,tree:tree.sha,parents:previous?[previous]:[]})
if(previous) execFileSync('gh',['api','-X','PATCH','repos/'+repo+'/git/refs/heads/latest','-f','sha='+commit.sha])
else api('git/refs',{ref:'refs/heads/latest',sha:commit.sha})
