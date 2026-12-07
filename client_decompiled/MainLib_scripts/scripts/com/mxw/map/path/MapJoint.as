package com.mxw.map.path
{
   import com.mxw.map.data.Portal;
   
   public class MapJoint
   {
      
      public var reached:Boolean = false;
      
      public var mapId:int;
      
      public var portal:Portal;
      
      public function MapJoint(param1:int, param2:Portal)
      {
         super();
         this.mapId = param1;
         this.portal = param2;
      }
   }
}

