import {test} from 'node:test';
import assert from 'node:assert/strict';
import {safeWishlist,exchangeToday} from '../src/validation.mjs';
test('safe optional wishlist links',()=>{for(const s of ['', 'https://example.com','HTTP://example.com/a?q=1#x','https://shop.example.com:443/gift'])assert.equal(safeWishlist(s),true,s)});
test('unsafe and malformed links rejected',()=>{for(const s of ['javascript:void(0)','data:text/html,x','//example.com','https://','https://example.com@evil.com','https://example.com\\evil','https://example.com/a b','https://example.com:99999','https://example.com/\n',' https://example.com',null])assert.equal(safeWishlist(s),false,String(s))});
test('UTC date boundary is deterministic',()=>{assert.equal(exchangeToday(new Date('2026-12-22T23:59:59Z')),'2026-12-22');assert.equal(exchangeToday(new Date('2026-12-23T00:00:00Z')),'2026-12-23')});
test('additional host and length boundaries',()=>{for(const s of ['https://999.999.999.999','https://example.123','https://example.com:65536','https://'+ 'a'.repeat(64)+'.com','https://example.com/'+ 'a'.repeat(500),'https://example.com/\u007f','https://example.com/\u00a0'])assert.equal(safeWishlist(s),false,s);for(const s of ['https://example.com:65535/a','https://example.com/%E2%9C%A8','https://xn--bcher-kva.de'])assert.equal(safeWishlist(s),true,s)});
