package com.mxw.common
{
   import flash.utils.ByteArray;
   
   public class DatCrypto
   {
      
      private static var _rk:Vector.<uint> = null;
      
      private static var _hasKey:Boolean = false;
      
      private static const HEADER_SIZE:int = 48;
      
      private static const SBOX:Vector.<uint> = Vector.<uint>([99,124,119,123,242,107,111,197,48,1,103,43,254,215,171,118,202,130,201,125,250,89,71,240,173,212,162,175,156,164,114,192,183,253,147,38,54,63,247,204,52,165,229,241,113,216,49,21,4,199,35,195,24,150,5,154,7,18,128,226,235,39,178,117,9,131,44,26,27,110,90,160,82,59,214,179,41,227,47,132,83,209,0,237,32,252,177,91,106,203,190,57,74,76,88,207,208,239,170,251,67,77,51,133,69,249,2,127,80,60,159,168,81,163,64,143,146,157,56,245,188,182,218,33,16,255,243,210,205,12,19,236,95,151,68,23,196,167,126,61,100,93,25,115,96,129,79,220,34,42,144,136,70,238,184,20,222,94,11,219,224,50,58,10,73,6,36,92,194,211,172,98,145,149,228,121,231,200,55,109,141,213,78,169,108,86,244,234,101,122,174,8,186,120,37,46,28,166,180,198,232,221,116,31,75,189,139,138,112,62,181,102,72,3,246,14,97,53,87,185,134,193,29,158,225,248,152,17,105,217,142,148,155,30,135,233,206,85,40,223,140,161,137,13,191,230,66,104,65,153,45,15,176,84,187,22]);
      
      private static const RCON:Vector.<uint> = Vector.<uint>([0,1,2,4,8,16,32,64,128,27,54]);
      
      public function DatCrypto()
      {
         super();
      }
      
      public static function setKeyHex(hex:String) : void
      {
         if(hex == null)
         {
            return;
         }
         var clean:String = "";
         var i:int = 0;
         var ch:String = null;
         while(i < hex.length)
         {
            ch = hex.charAt(i);
            if(ch >= "0" && ch <= "9" || ch >= "a" && ch <= "f" || ch >= "A" && ch <= "F")
            {
               clean += ch;
            }
            i++;
         }
         if(clean.length < 32)
         {
            return;
         }
         var key:Vector.<uint> = new Vector.<uint>(16,true);
         i = 0;
         while(i < 16)
         {
            key[i] = parseInt(clean.substr(i * 2,2),16);
            i++;
         }
         _expandKey(key);
         _hasKey = true;
      }
      
      public static function isEncrypted(data:ByteArray) : Boolean
      {
         return data != null && data.length >= HEADER_SIZE && data[0] == 88 && data[1] == 71 && data[2] == 68 && data[3] == 50;
      }
      
      public static function decrypt(data:ByteArray) : ByteArray
      {
         if(!isEncrypted(data))
         {
            return data;
         }
         if(!_hasKey)
         {
            throw new Error("DatCrypto: dat密钥未设置(K_dat)");
         }
         if(data[4] != 1 || data[5] != 1)
         {
            throw new Error("DatCrypto: 不支持的dat版本/算法");
         }
         var salt:Vector.<uint> = new Vector.<uint>(8,true);
         var iv:Vector.<uint> = new Vector.<uint>(16,true);
         var i:int = 0;
         while(i < 8)
         {
            salt[i] = data[8 + i];
            i++;
         }
         i = 0;
         while(i < 16)
         {
            iv[i] = data[16 + i];
            i++;
         }
         var plainLen:uint = _readUInt32LE(data,32);
         var crc:uint = _readUInt32LE(data,36);
         var mix:uint = _readUInt32LE(data,40);
         var mix2:uint = _readUInt32LE(data,44);
         var expectedMix2:uint = uint(mix ^ crc ^ 1834636961);
         if(expectedMix2 != mix2)
         {
            throw new Error("DatCrypto: 头校验失败 exp=" + expectedMix2 + " got=" + mix2);
         }
         var cipher:ByteArray = new ByteArray();
         cipher.writeBytes(data,HEADER_SIZE,data.length - HEADER_SIZE);
         cipher.position = 0;
         var obf:ByteArray = _ctr(cipher,iv);
         var plain:ByteArray = _deobfuscate(obf,salt,iv);
         if(plain.length != plainLen)
         {
            throw new Error("DatCrypto: 明文长度校验失败");
         }
         if(_crc32(plain) != crc)
         {
            throw new Error("DatCrypto: CRC校验失败");
         }
         if(_mixTag(plain,salt,iv) != mix)
         {
            throw new Error("DatCrypto: 完整性校验失败");
         }
         plain.position = 0;
         return plain;
      }
      
      private static function _ctr(input:ByteArray, iv:Vector.<uint>) : ByteArray
      {
         var out:ByteArray = new ByteArray();
         var counter:Vector.<uint> = new Vector.<uint>(16,true);
         var ks:Vector.<uint> = new Vector.<uint>(16,true);
         var i:int = 0;
         while(i < 16)
         {
            counter[i] = iv[i];
            i++;
         }
         var off:int = 0;
         var blk:int = 0;
         while(off < input.length)
         {
            _encryptBlock(counter,ks);
            blk = input.length - off;
            if(blk > 16)
            {
               blk = 16;
            }
            i = 0;
            while(i < blk)
            {
               out.writeByte((input[off + i] ^ ks[i]) & 0xFF);
               i++;
            }
            off += blk;
            _incCounter(counter);
         }
         out.position = 0;
         return out;
      }
      
      private static function _deobfuscate(input:ByteArray, salt:Vector.<uint>, iv:Vector.<uint>) : ByteArray
      {
         var out:ByteArray = new ByteArray();
         var seed:uint = _initSeed(salt,iv,input.length);
         var i:int = 0;
         var rot:int = 0;
         var mask:uint = 0;
         var v:uint = 0;
         while(i < input.length)
         {
            seed = _nextSeed(seed ^ _rk[i & 0x0F] << (i & 3) * 8 ^ salt[i & 7] ^ iv[i & 0x0F] ^ uint(i));
            rot = seed >> 27 & 7;
            mask = uint(seed ^ seed >> 8 ^ _rk[i * 5 & 0x0F]);
            v = _ror8(input[i],rot);
            out.writeByte((v ^ mask ^ salt[i * 3 & 7]) & 0xFF);
            i++;
         }
         out.position = 0;
         return out;
      }
      
      private static function _initSeed(salt:Vector.<uint>, iv:Vector.<uint>, length:int) : uint
      {
         var seed:uint = uint(0x91E10DA5 ^ uint(length));
         var i:int = 0;
         while(i < 16)
         {
            seed = _nextSeed(seed ^ _rk[i] << (i & 3) * 8 ^ iv[i]);
            i++;
         }
         seed ^= _readVecUInt32LE(salt,0);
         return _nextSeed(seed ^ _readVecUInt32LE(salt,4));
      }
      
      private static function _mixTag(data:ByteArray, salt:Vector.<uint>, iv:Vector.<uint>) : uint
      {
         var h:uint = uint(0x7F4A7C15 ^ data.length);
         var i:int = 0;
         var v:uint = 0;
         while(i < data.length)
         {
            v = uint(data[i] ^ _rk[i & 0x0F] ^ salt[i * 3 & 7] ^ iv[i * 5 & 0x0F]);
            h = _nextSeed(h ^ v + uint(i) * 131);
            i++;
         }
         return h;
      }
      
      private static function _crc32(data:ByteArray) : uint
      {
         var crc:uint = 4294967295;
         var i:int = 0;
         var j:int = 0;
         while(i < data.length)
         {
            crc ^= data[i];
            j = 0;
            while(j < 8)
            {
               crc = uint((crc & 1) != 0 ? crc >>> 1 ^ 0xEDB88320 : crc >>> 1);
               j++;
            }
            i++;
         }
         return ~crc;
      }
      
      private static function _readUInt32LE(data:ByteArray, offset:int) : uint
      {
         return uint(data[offset] | data[offset + 1] << 8 | data[offset + 2] << 16 | data[offset + 3] << 24);
      }
      
      private static function _readVecUInt32LE(v:Vector.<uint>, offset:int) : uint
      {
         return uint(v[offset] | v[offset + 1] << 8 | v[offset + 2] << 16 | v[offset + 3] << 24);
      }
      
      private static function _nextSeed(s:uint) : uint
      {
         s ^= s << 13;
         s ^= s >>> 17;
         s ^= s << 5;
         return uint(s + 2654435769);
      }
      
      private static function _ror8(b:uint, bits:int) : uint
      {
         bits &= 7;
         if(bits == 0)
         {
            return b & 0xFF;
         }
         return (b >>> bits | b << 8 - bits) & 0xFF;
      }
      
      private static function _incCounter(c:Vector.<uint>) : void
      {
         var i:int = 15;
         while(i >= 0)
         {
            c[i] = c[i] + 1 & 0xFF;
            if(c[i] != 0)
            {
               break;
            }
            i--;
         }
      }
      
      private static function _expandKey(key:Vector.<uint>) : void
      {
         var rk:Vector.<uint> = new Vector.<uint>(176,true);
         var i:int = 0;
         while(i < 16)
         {
            rk[i] = key[i];
            i++;
         }
         var bytes:int = 16;
         var rc:int = 1;
         var t:Vector.<uint> = new Vector.<uint>(4,true);
         var tmp:uint = 0;
         while(bytes < 176)
         {
            i = 0;
            while(i < 4)
            {
               t[i] = rk[bytes - 4 + i];
               i++;
            }
            if(bytes % 16 == 0)
            {
               tmp = t[0];
               t[0] = t[1];
               t[1] = t[2];
               t[2] = t[3];
               t[3] = tmp;
               i = 0;
               while(i < 4)
               {
                  t[i] = SBOX[t[i]];
                  i++;
               }
               t[0] ^= RCON[rc];
               rc++;
            }
            i = 0;
            while(i < 4)
            {
               rk[bytes] = rk[bytes - 16] ^ t[i];
               bytes++;
               i++;
            }
         }
         _rk = rk;
      }
      
      private static function _encryptBlock(input:Vector.<uint>, output:Vector.<uint>) : void
      {
         var s:Vector.<uint> = new Vector.<uint>(16,true);
         var i:int = 0;
         while(i < 16)
         {
            s[i] = input[i];
            i++;
         }
         _addRoundKey(s,0);
         var r:int = 1;
         while(r < 10)
         {
            _subBytes(s);
            _shiftRows(s);
            _mixColumns(s);
            _addRoundKey(s,r);
            r++;
         }
         _subBytes(s);
         _shiftRows(s);
         _addRoundKey(s,10);
         i = 0;
         while(i < 16)
         {
            output[i] = s[i];
            i++;
         }
      }
      
      private static function _addRoundKey(s:Vector.<uint>, round:int) : void
      {
         var o:int = round * 16;
         var i:int = 0;
         while(i < 16)
         {
            s[i] ^= _rk[o + i];
            i++;
         }
      }
      
      private static function _subBytes(s:Vector.<uint>) : void
      {
         var i:int = 0;
         while(i < 16)
         {
            s[i] = SBOX[s[i]];
            i++;
         }
      }
      
      private static function _shiftRows(s:Vector.<uint>) : void
      {
         var t:uint = 0;
         t = s[1];
         s[1] = s[5];
         s[5] = s[9];
         s[9] = s[13];
         s[13] = t;
         t = s[2];
         s[2] = s[10];
         s[10] = t;
         t = s[6];
         s[6] = s[14];
         s[14] = t;
         t = s[15];
         s[15] = s[11];
         s[11] = s[7];
         s[7] = s[3];
         s[3] = t;
      }
      
      private static function _xtime(x:uint) : uint
      {
         return (x << 1 ^ (x >> 7 & 1) * 27) & 0xFF;
      }
      
      private static function _mixColumns(s:Vector.<uint>) : void
      {
         var c:int = 0;
         var i:int = 0;
         var a0:uint = 0;
         var a1:uint = 0;
         var a2:uint = 0;
         var a3:uint = 0;
         var tt:uint = 0;
         while(c < 4)
         {
            i = c * 4;
            a0 = s[i];
            a1 = s[i + 1];
            a2 = s[i + 2];
            a3 = s[i + 3];
            tt = uint(a0 ^ a1 ^ a2 ^ a3);
            s[i] = a0 ^ tt ^ _xtime(a0 ^ a1) & 0xFF;
            s[i + 1] = a1 ^ tt ^ _xtime(a1 ^ a2) & 0xFF;
            s[i + 2] = a2 ^ tt ^ _xtime(a2 ^ a3) & 0xFF;
            s[i + 3] = a3 ^ tt ^ _xtime(a3 ^ a0) & 0xFF;
            c++;
         }
      }
   }
}

