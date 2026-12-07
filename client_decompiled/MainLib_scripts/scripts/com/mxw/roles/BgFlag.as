package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.data.war.WarFlagColor;
   import com.mxw.roles.avatar.PickableGameObject;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class BgFlag extends PickableGameObject implements IALayerItem
   {
      
      public var objectId:int = 0;
      
      protected var _aLayerIndex:int;
      
      private var _tf:TextField;
      
      public var color:int = 0;
      
      protected var _inLayerNow:Boolean = false;
      
      protected var _aLayerDepth:int;
      
      public function BgFlag(param1:int, param2:int, param3:Point)
      {
         super();
         this.objectId = param2;
         _toLoopThisAction = true;
         this.setFlagColor(param1);
         ALayerManager.getInstance().getALayer(2).addChild(this);
         x = param3.x;
         y = param3.y;
         play();
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      override public function release() : void
      {
         super.release();
         ALayerManager.getInstance().removeChild(this);
      }
      
      override public function get pickDesc() : String
      {
         return LangUtilCore.get("PICKING_FLAG");
      }
      
      override public function get pickable() : Boolean
      {
         return Boolean(API.world.bgFlagHandler.canPick(this));
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      public function setFlagColor(param1:int) : void
      {
         var _loc2_:int = 0;
         if(API.world.bgFlagHandler.pickTarget == this)
         {
            API.world.bgFlagHandler.stopPicking();
         }
         this.color = param1;
         switch(param1)
         {
            case WarFlagColor.RED:
               _loc2_ = 0;
               break;
            case WarFlagColor.BLUE:
               _loc2_ = 2;
               break;
            case WarFlagColor.YELLOW:
               _loc2_ = 1;
         }
         setSkin(ImgType.Etc,["effects"],["bgFlags"],_loc2_);
      }
      
      public function get flagColor() : int
      {
         return this.color;
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.RANKCHAR;
      }
      
      override public function onPick() : void
      {
         if(API.map.nowInNinja3v3)
         {
            API.client.requestNinja3v3FlagOccupation(this.objectId);
         }
         else
         {
            API.client.requestWar3V3_flagOccupation(this.objectId);
         }
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function get foothodY() : int
      {
         return 0;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      protected function render1() : void
      {
         this._tf = new TextField();
         this._tf.multiline = this._tf.wordWrap = false;
         this._tf.autoSize = TextFieldAutoSize.LEFT;
         this._tf.mouseEnabled = false;
         this._tf.selectable = false;
         this._tf.filters = Util.getFilter();
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.size = 12;
         _loc1_.color = 16777215;
         _loc1_.align = TextFormatAlign.LEFT;
         this._tf.defaultTextFormat = _loc1_;
         this._tf.setTextFormat(_loc1_);
         this._tf.text = "name";
         this._tf.y = 10;
         this._tf.x = -this._tf.textWidth / 2;
         addChild(this._tf);
      }
   }
}

