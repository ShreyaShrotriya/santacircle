import { test } from 'node:test';
import assert from 'node:assert/strict';
import { draw, invitationCode } from '../src/draw.mjs';
for (const n of [3,4,5,10,50,100]) test(`valid assignments for ${n} participants`, () => {
  const ids = Array.from({length:n}, (_,i)=>`member-${i}`);
  for(let run=0;run<100;run++) {
    const result=draw(ids);
    assert.deepEqual(result.map(x=>x.giverId),ids);
    assert.deepEqual(result.map(x=>x.recipientId).sort(), [...ids].sort());
    assert.ok(result.every(x=>x.giverId!==x.recipientId));
  }
});
test('invalid rosters rejected',()=>{for(const x of [null,[],['a','b'],['a','a','b'],['a','b',''],Array.from({length:101},(_,i)=>String(i))]) assert.throws(()=>draw(x));});
test('input remains unchanged',()=>{const ids=Object.freeze(['a','b','c']);draw(ids);assert.deepEqual(ids,['a','b','c']);});
test('invitation code format',()=>{for(let i=0;i<100;i++)assert.match(invitationCode(),/^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{8}$/);});
