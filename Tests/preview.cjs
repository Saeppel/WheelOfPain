const fs=require('fs'),assert=require('assert')
const script=fs.readFileSync(__dirname+'/Vorschau.html','utf8').split('<script>')[1].split('</script>')[0]
const noop=()=>{}, elements={}, results=[], steps=[]
const context=new Proxy({},{get:()=>noop})
function element(){return {append:noop,prepend:p=>results.push(p.textContent),getContext:()=>context,checked:true,selectedIndex:0,options:[{},{},{}],value:'A\nB'}}
const document={createElement:element,getElementById:id=>elements[id]??=element()}
new Function('document','requestAnimationFrame','setTimeout',script)(document,fn=>steps.push(()=>fn(performance.now()+6100)),fn=>steps.push(fn))
elements.wipe.onclick()
assert.equal(steps.length,0)
elements.combat.checked=false
document.oninput()
while(steps.length)steps.shift()()
assert.equal(results.length,3)
console.log(results)
