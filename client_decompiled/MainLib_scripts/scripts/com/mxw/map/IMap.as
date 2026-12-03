package com.mxw.map
{
   import com.mxw.map.data.MapData;
   import flash.geom.Rectangle;
   
   public interface IMap
   {
      
      function get scrollRect() : Rectangle;
      
      function set scrollRect(param1:Rectangle) : void;
      
      function set data(param1:MapData) : void;
      
      function get viewRect() : Rectangle;
      
      function get data() : MapData;
   }
}

