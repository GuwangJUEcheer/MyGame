package com.mxw.net.utils
{
   import flash.utils.describeType;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
   public class DescribeTypeCache
   {
      
      private static var typeCache:Object = {};
      
      public function DescribeTypeCache()
      {
         super();
      }
      
      public static function describeType(param1:*) : DescribeTypeCacheRecord
      {
         var _loc2_:String = null;
         var _loc3_:XML = null;
         var _loc4_:DescribeTypeCacheRecord = null;
         if(param1 is String)
         {
            _loc2_ = param1;
         }
         else
         {
            _loc2_ = getQualifiedClassName(param1);
         }
         if(_loc2_ in typeCache)
         {
            return typeCache[_loc2_];
         }
         if(param1 is String)
         {
            param1 = getDefinitionByName(param1);
         }
         _loc3_ = XML(flash.utils.describeType(param1));
         _loc4_ = new DescribeTypeCacheRecord();
         _loc4_.typeDescription = _loc3_;
         _loc4_.typeName = _loc2_;
         typeCache[_loc2_] = _loc4_;
         return _loc4_;
      }
   }
}

