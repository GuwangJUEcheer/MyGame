package com.mxw.map.renders
{
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.CommonToolTip;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.map.data.MapTip;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   
   public class MapTipRender extends MovieClip implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      public var image:*;
      
      protected var _inLayerNow:Boolean = false;
      
      public var data:MapTip;
      
      protected var _aLayerDepth:int;
      
      private var _mapTip:CommonToolTip = null;
      
      public function MapTipRender(param1:MapTip)
      {
         super();
         this.data = param1;
         this.render();
         this._mapTip = new CommonToolTip(16538122,12,336717,100);
         var _loc2_:String = StringTool.getMapTipString(param1.mapId,param1.index,"Desc");
         if(_loc2_)
         {
            this._mapTip.text = "<font color=\'#ffffff\'>" + StringTool.getMapTipString(param1.mapId,param1.index,"Title") + "</font><br>" + _loc2_;
         }
         else
         {
            this._mapTip.text = "<font color=\'#ffffff\'>" + StringTool.getMapTipString(param1.mapId,param1.index,"Title") + "</font>";
         }
         this._mapTip.mouseEnabled = this._mapTip.mouseChildren = false;
         if(param1.type == 0)
         {
            addEventListener(MouseEvent.ROLL_OVER,this.onOverMe);
            addEventListener(MouseEvent.ROLL_OUT,this.onOutMe);
         }
      }
      
      public function hideTip() : void
      {
         ALayerManager.getInstance().removeChild(this._mapTip);
      }
      
      private function onMoveOnMe(param1:MouseEvent) : void
      {
         this._mapTip.x = stage.mouseX;
         this._mapTip.y = stage.mouseY + 15 + this._mapTip.paneHeight;
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      protected function render() : void
      {
         graphics.beginFill(16777215,0.5);
         graphics.drawRect(0,0,this.data.x2 - this.data.x1,this.data.y2 - this.data.y1);
         graphics.endFill();
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.TOP;
      }
      
      private function onOverMe(param1:MouseEvent) : void
      {
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMoveOnMe);
         stage.addChild(this._mapTip);
         this._mapTip.x = stage.mouseX;
         this._mapTip.y = stage.mouseY + 15 + this._mapTip.paneHeight;
      }
      
      public function showTip() : void
      {
         this._mapTip.x = this.data.x1 + this._mapTip.panelWidth / 2;
         this._mapTip.y = this.data.y1 + this._mapTip.paneHeight;
         ALayerManager.getInstance().addChild(ALayerManager.getInstance().getALayer(7),this._mapTip);
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      private function onOutMe(param1:MouseEvent) : void
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveOnMe);
         stage.removeChild(this._mapTip);
      }
      
      public function get foothodY() : int
      {
         return 0;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
   }
}

