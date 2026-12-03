package com.mxw.common
{
   import flash.utils.ByteArray;
   
   public class ResCrypto
   {
      
      private static var _rk:Vector.<uint> = null;
      
      private static var _hasKey:Boolean = false;
      
      private static const SBOX:Vector.<uint> = Vector.<uint>([99,124,119,123,242,107,111,197,48,1,103,43,254,215,171,118,202,130,201,125,250,89,71,240,173,212,162,175,156,164,114,192,183,253,147,38,54,63,247,204,52,165,229,241,113,216,49,21,4,199,35,195,24,150,5,154,7,18,128,226,235,39,178,117,9,131,44,26,27,110,90,160,82,59,214,179,41,227,47,132,83,209,0,237,32,252,177,91,106,203,190,57,74,76,88,207,208,239,170,251,67,77,51,133,69,249,2,127,80,60,159,168,81,163,64,143,146,157,56,245,188,182,218,33,16,255,243,210,205,12,19,236,95,151,68,23,196,167,126,61,100,93,25,115,96,129,79,220,34,42,144,136,70,238,184,20,222,94,11,219,224,50,58,10,73,6,36,92,194,211,172,98,145,149,228,121,231,200,55,109,141,213,78,169,108,86,244,234,101,122,174,8,186,120,37,46,28,166,180,198,232,221,116,31,75,189,139,138,112,62,181,102,72,3,246,14,97,53,87,185,134,193,29,158,225,248,152,17,105,217,142,148,155,30,135,233,206,85,40,223,140,161,137,13,191,230,66,104,65,153,45,15,176,84,187,22]);
      
      private static const RCON:Vector.<uint> = Vector.<uint>([0,1,2,4,8,16,32,64,128,27,54]);
      
      public function ResCrypto()
      {
         super();
      }
      
      public static function get hasKey() : Boolean
      {
         return _hasKey;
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
         if(data == null || data.length < 24)
         {
            return false;
         }
         return data[0] == 88 && data[1] == 88 && data[2] == 71 && data[3] == 49;
      }
      
      public static function decrypt(data:ByteArray) : ByteArray
      {
         if(!isEncrypted(data))
         {
            return data;
         }
         if(!_hasKey)
         {
            throw new Error("ResCrypto: 资源密钥未设置(K_res)");
         }
         if(data[4] != 1 || data[5] != 1)
         {
            throw new Error("ResCrypto: 不支持的资源版本/算法");
         }
         var counter:Vector.<uint> = new Vector.<uint>(16,true);
         var i:int = 0;
         while(i < 16)
         {
            counter[i] = data[8 + i];
            i++;
         }
         var clen:int = data.length - 24;
         var out:ByteArray = new ByteArray();
         var ks:Vector.<uint> = new Vector.<uint>(16,true);
         var off:int = 0;
         var blk:int = 0;
         var j:int = 0;
         while(off < clen)
         {
            _encryptBlock(counter,ks);
            blk = clen - off;
            if(blk > 16)
            {
               blk = 16;
            }
            j = 0;
            while(j < blk)
            {
               out.writeByte((data[24 + off + j] ^ ks[j]) & 0xFF);
               j++;
            }
            off += blk;
            _incCounter(counter);
         }
         out.position = 0;
         return out;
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
         while(c < 4)
         {
            i = c * 4;
            var a0:uint = s[i];
            var a1:uint = s[i + 1];
            var a2:uint = s[i + 2];
            var a3:uint = s[i + 3];
            var tt:uint = uint(a0 ^ a1 ^ a2 ^ a3);
            s[i] = (a0 ^ tt ^ _xtime(a0 ^ a1)) & 0xFF;
            s[i + 1] = (a1 ^ tt ^ _xtime(a1 ^ a2)) & 0xFF;
            s[i + 2] = (a2 ^ tt ^ _xtime(a2 ^ a3)) & 0xFF;
            s[i + 3] = (a3 ^ tt ^ _xtime(a3 ^ a0)) & 0xFF;
            c++;
         }
      }
   }
}

