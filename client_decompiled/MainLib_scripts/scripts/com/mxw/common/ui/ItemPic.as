package com.mxw.common.ui
{
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.PicTool;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   
   public class ItemPic extends MovieClip
   {
      
      public static const TYPE_ITEM:int = 1;
      
      public static const TYPE_MESO:int = 2;
      
      public static const TYPE_SHENQI:int = 3;
      
      private var _type:int = 0;
      
      private var _f:FrameQueueAnimation;
      
      private var _iconType:String;
      
      private var _id:int;
      
      public function ItemPic(param1:int, param2:int, param3:String)
      {
         super();
         this._type = param1;
         this._iconType = param3;
         this._id = param2;
         this.createIt();
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      private function createItemMesoNow() : void
      {
         var _loc1_:Object = PicTool.getItemObject(this._id);
         var _loc2_:Object = _loc1_[this._iconType];
         this._f = new FrameQueueAnimation();
         this._f.data = _loc2_;
         addChild(this._f);
      }
      
      public function createItemMeso() : void
      {
         var _loc1_:Object = PicTool.getItemObject(this._id);
         if(_loc1_ == null)
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteTypeMeso);
         }
         else
         {
            this.createItemMesoNow();
         }
      }
      
      public function createItemShenQi() : void
      {
         var _loc1_:Object = PicTool.getItemObject(this._id);
         if(_loc1_ == null)
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteTypeShenQi);
         }
         else
         {
            this.createItemShenQiNow();
         }
      }
      
      private function oncompleteTypeMeso(param1:DatManagerEvent) : void
      {
         if(param1.datType != "Item")
         {
            return;
         }
         var _loc2_:Object = PicTool.getItemObject(this._id);
         if(_loc2_ != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteTypeMeso);
            this.createItemMeso();
         }
      }
      
      public function createIt() : void
      {
         switch(this._type)
         {
            case TYPE_ITEM:
               this.createTypeItem();
               break;
            case TYPE_MESO:
               this.createItemMeso();
               break;
            case TYPE_SHENQI:
               this.createItemShenQi();
         }
      }
      
      private function oncompleteTypeShenQi(param1:DatManagerEvent) : void
      {
         if(param1.datType != "Item")
         {
            return;
         }
         var _loc2_:Object = PicTool.getItemObject(this._id);
         if(_loc2_ != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteTypeShenQi);
            this.createItemShenQiNow();
         }
      }
      
      public function createTypeItem() : void
      {
         var _loc1_:int = 34;
         var _loc2_:int = 34;
         if(this._iconType == PicTool.ICON_DROPUP)
         {
            _loc1_ = 60;
            _loc2_ = 150;
         }
         this.getBlankMC(_loc1_,_loc2_);
         var _loc3_:Object = PicTool.getItemObject(this._id);
         if(_loc3_ == null)
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteTypeItem);
         }
         else
         {
            this.createTypeItemNow();
         }
      }
      
      private function oncompleteTypeItem(param1:DatManagerEvent) : void
      {
         if(param1.datType != "Item")
         {
            return;
         }
         var _loc2_:Object = PicTool.getItemObject(this._id);
         if(_loc2_ != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteTypeItem);
            this.createTypeItemNow();
         }
      }
      
      public function createTypeItemNow() : void
      {
         var _loc2_:* = undefined;
         var _loc4_:* = undefined;
         var _loc1_:Object = PicTool.getItemObject(this._id);
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc1_,["info",this._iconType]);
         if(FrameQueueAnimation.isFrameQueueData(_loc3_))
         {
            _loc2_ = FrameQueueAnimation.fromObject(_loc3_);
         }
         else
         {
            _loc2_ = new ByteArrayImage();
            _loc4_ = ObjectAccessor.getFromObject(_loc1_,["info",this._iconType,"value"]);
            _loc2_.data = _loc4_;
            _loc2_.origin = ObjectAccessor.getFromObject(_loc1_,["info",this._iconType,"origin"]);
         }
         addChild(_loc2_ as DisplayObject);
         if(this._iconType == PicTool.ICON || this._iconType == PicTool.ICON_ADVANCE)
         {
            _loc2_.x = 17;
            _loc2_.y = 17;
         }
         else if(this._iconType == PicTool.ICON_DROPUP)
         {
            _loc2_.x = 30;
            _loc2_.y = 75;
         }
      }
      
      private function createItemShenQiNow() : void
      {
         var _loc1_:Object = PicTool.getItemObject(this._id);
         var _loc2_:String = this._iconType;
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc1_,["info",_loc2_]);
         this._f = FrameQueueAnimation.fromObject(_loc3_);
         this._f.data = _loc3_;
         addChild(this._f);
      }
      
      public function getBlankMC(param1:int, param2:int, param3:uint = 0, param4:Number = 0) : void
      {
         var _loc5_:Graphics = graphics;
         _loc5_.clear();
         _loc5_.beginFill(param3,param4);
         _loc5_.drawRect(0,0,param1,param2);
         _loc5_.endFill();
      }
      
      public function tick(param1:int) : void
      {
         if(this._f)
         {
            this._f.tick(param1);
         }
      }
   }
}

