package com.mxw.data.mai
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.attribute.SubAttribute;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   
   public class MaiStatistic implements ISerializable
   {
      
      public var totalPointCount:int;
      
      public var totalExplodedPointCount:int;
      
      public var explodedPointMap:Dictionary;
      
      public var totalAttrGain:SubAttribute;
      
      public var totalExpGainCount:int;
      
      public var totalExpGain:Number;
      
      public var listId:int;
      
      public function MaiStatistic()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         this.listId = param1.readShort();
         this.totalExplodedPointCount = param1.readShort();
         this.totalPointCount = param1.readShort();
         this.totalExpGain = param1.readDouble();
         this.totalAttrGain = new SubAttribute();
         this.totalAttrGain.decode(param1);
         this.explodedPointMap = new Dictionary();
         var _loc2_:int = param1.readShort();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readShort();
            _loc5_ = param1.readShort();
            this.explodedPointMap[_loc4_] = _loc5_;
            _loc3_++;
         }
         this.totalExpGainCount = param1.readShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemeneted");
      }
   }
}

