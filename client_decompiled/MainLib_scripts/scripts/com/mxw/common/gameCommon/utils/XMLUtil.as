package com.mxw.common.gameCommon.utils
{
   import flash.geom.Point;
   
   public class XMLUtil
   {
      
      public function XMLUtil()
      {
         super();
      }
      
      public static function readVector(param1:XML, param2:String) : Point
      {
         var ret:Point = null;
         var x:int = 0;
         var y:int = 0;
         var xml:XML = param1;
         var name:String = param2;
         x = int(xml.children().(@name == name)[0].@x);
         y = int(xml.children().(@name == name)[0].@y);
         ret = new Point(x,y);
         return ret;
      }
      
      public static function readInt(param1:XML, param2:String) : int
      {
         var ret:int = 0;
         var xml:XML = param1;
         var name:String = param2;
         ret = int(xml.children().(@name == name)[0].@value);
         return ret;
      }
      
      public static function readFloat(param1:XML, param2:String) : Number
      {
         var ret:Number = NaN;
         var xml:XML = param1;
         var name:String = param2;
         ret = Number(xml.children().(@name == name)[0].@value);
         return ret;
      }
      
      public static function readString(param1:XML, param2:String) : String
      {
         var ret:String = null;
         var xml:XML = param1;
         var name:String = param2;
         ret = String(xml.children().(@name == name)[0].@value);
         return ret;
      }
   }
}

