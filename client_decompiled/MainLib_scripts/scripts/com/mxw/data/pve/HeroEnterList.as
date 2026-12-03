package com.mxw.data.pve
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class HeroEnterList implements ISerializable
   {
      
      public var tabId:int = 0;
      
      public var list:Array = null;
      
      public function HeroEnterList()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:HeroEnterItem = null;
         this.tabId = param1.readInt();
         this.list = new Array();
         var _loc2_:int = param1.readInt();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new HeroEnterItem();
            _loc4_.decode(param1);
            this.list.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

