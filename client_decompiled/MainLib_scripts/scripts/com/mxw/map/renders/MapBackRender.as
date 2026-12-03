package com.mxw.map.renders
{
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.map.MapTool;
   import com.mxw.map.data.Back;
   import flash.display.MovieClip;
   
   public class MapBackRender extends MovieClip
   {
      
      public var data:Back;
      
      public var image:ByteArrayImage;
      
      public function MapBackRender(param1:Back)
      {
         super();
         this.data = param1;
         this.render();
      }
      
      protected function render() : void
      {
         this.image = MapTool.getBack(this.data.bS,this.data.no,this.data.type);
         if(this.image)
         {
            addChild(this.image);
         }
      }
   }
}

