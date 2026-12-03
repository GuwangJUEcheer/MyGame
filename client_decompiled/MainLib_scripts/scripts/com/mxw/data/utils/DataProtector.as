package com.mxw.data.utils
{
   public class DataProtector
   {
      
      private var _ce:Boolean = false;
      
      private var _arySum:Array;
      
      private var _aryValue:Array;
      
      private const _sum:int = rnd(10000000,20000000);
      
      private var _dataNum:int;
      
      public function DataProtector(param1:int, param2:Array = null)
      {
         super();
         this._dataNum = param1;
         this._arySum = [];
         this._aryValue = [];
         var _loc3_:int = 0;
         while(_loc3_ < this._dataNum)
         {
            this._aryValue[_loc3_] = param2 != null ? param2[_loc3_] : 0;
            this._arySum[_loc3_] = this._sum - this._aryValue[_loc3_];
            _loc3_++;
         }
      }
      
      public static function rnd(param1:int, param2:int) : int
      {
         return Math.floor(Math.random() * (param2 - param1 + 1)) + param1;
      }
      
      public function readIndex(param1:int) : int
      {
         return this._aryValue[param1];
      }
      
      public function set ce(param1:Boolean) : void
      {
         if(this._ce)
         {
            return;
         }
         this._ce = param1;
      }
      
      public function writeNumber(param1:int, param2:Number, param3:Boolean = true) : void
      {
         if(param3)
         {
            if(!this.checkMemory())
            {
               this.ce = true;
               return;
            }
         }
         this._aryValue[param1] = param2;
         this._arySum[param1] = this._sum - param2;
      }
      
      public function get ce() : Boolean
      {
         return this._ce;
      }
      
      public function writeIndex(param1:int, param2:int, param3:Boolean = true) : void
      {
         if(param3)
         {
            if(!this.checkMemory())
            {
               this.ce = true;
               return;
            }
         }
         this._aryValue[param1] = param2;
         this._arySum[param1] = this._sum - param2;
      }
      
      public function checkMemory() : Boolean
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._dataNum)
         {
            if(this._arySum[_loc1_] + this._aryValue[_loc1_] != this._sum)
            {
               return false;
            }
            _loc1_++;
         }
         return true;
      }
      
      public function get dataNum() : int
      {
         return this._dataNum;
      }
      
      public function readNumber(param1:int) : Number
      {
         return this._aryValue[param1];
      }
   }
}

