package com.mxw
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.roles.avatar.PickableGameObject;
   import flash.geom.Point;
   
   public class Chest extends PickableGameObject implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      public var id:int = 10001;
      
      protected var _inLayerNow:Boolean = false;
      
      protected var _aLayerDepth:int;
      
      public var objectId:int = 0;
      
      public function Chest(param1:int, param2:Point, param3:int = 10001)
      {
         super();
         this.objectId = param1;
         ALayerManager.getInstance().getALayer(2).addChild(this);
         x = param2.x;
         y = param2.y;
         this.id = param3;
         setSkin(ImgType.Etc,["effects"],["chest"],0);
      }
      
      override public function get noPickWarning() : String
      {
         if(action == 1)
         {
            return "";
         }
         return LangUtilCore.get("CHEST_SHORT_OF_KEY");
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
      
      public function update(param1:Boolean) : void
      {
         setAction(param1 ? 1 : 0);
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.RANKCHAR;
      }
      
      override public function get pickDesc() : String
      {
         return LangUtilCore.get("PICKING_CHEST");
      }
      
      override public function get pickable() : Boolean
      {
         if(action == 1)
         {
            return false;
         }
         var _loc1_:Object = ImgUtil.getImg(ImgType.BaoXiang,this.id);
         var _loc2_:int = ObjectAccessor.getFromObject(_loc1_,["info","key"]);
         if(API.dataCenter.getItemById(_loc2_) == null)
         {
            return false;
         }
         return true;
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      override public function onPick() : void
      {
         API.client.requestBaoXiang_open(this.objectId);
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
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

