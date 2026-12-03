package com.mxw.game.world.dropItems
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.ItemPic;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.data.enums.EquipAptitudeType;
   import com.mxw.data.item.ItemDropInfo;
   import com.mxw.map.Map;
   import com.mxw.map.data.Foothold;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.avatar.RoleNamePane;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class DropItemSprite extends Sprite implements IDropItem, ITick, IALayerItem
   {
      
      public static const DISPAIR_TIME:int = 1000;
      
      public static const PICKUP_TIME:int = 600;
      
      protected var contentContainer:Sprite;
      
      protected var _upDownRnd:int;
      
      protected var _pickerer:AbstractLifeObject;
      
      protected var foothold:Foothold;
      
      protected var _yPerTime:Number;
      
      public var _noAirCartool:Boolean;
      
      private var _pickUpTimeLeft:int = 2000;
      
      protected var _footholdY:int = 0;
      
      protected var _itemBuble:MCFromDatDefine;
      
      protected var _isMeso:Boolean;
      
      protected var _pastTime:int;
      
      protected var h:Number = 115;
      
      protected var _rotationSpeed:Number = 2160;
      
      private var _nowPickUping:Boolean = false;
      
      protected var _aLayerDepth:int;
      
      protected var content:ItemPic;
      
      protected var _aLayerIndex:int;
      
      protected var _itemid:int;
      
      protected var _isShenQi:Boolean;
      
      protected var _itemObjId:int;
      
      protected var _inLayerNow:Boolean = false;
      
      protected var _timeDrop:int = 800;
      
      public var dispairDirectly:Boolean;
      
      private var _dispairTimiLeft:int = 1000;
      
      protected var _footholdId:int;
      
      protected var _pointFrom:Point;
      
      protected var _notInAirNow:Boolean;
      
      protected var yMinist:Number;
      
      protected var _ownerCharId:int;
      
      public const itemTouchRect:Rectangle = new Rectangle(-17,-34,34,34);
      
      protected var _pointTo:Point;
      
      protected var _equipAptitude:int;
      
      private var _namePane:RoleNamePane;
      
      protected var _touchUp:Boolean;
      
      public function DropItemSprite(param1:ItemDropInfo)
      {
         super();
         this._itemid = param1.itemId;
         this._ownerCharId = param1.ownerCharId;
         this._touchUp = param1.touchUp;
         this._pointFrom = param1.dropFrom.clone();
         this._pointTo = param1.dropTo.clone();
         this._itemObjId = param1.itemObjId;
         this._isMeso = param1.isMeso;
         this._isShenQi = ItemType.isItemAShenQi(this._itemid);
         this._notInAirNow = false;
         this._equipAptitude = param1.equipAptitude;
         this._upDownRnd = MathAD.rnd(0,600);
         this.dispairDirectly = false;
         this._footholdId = param1.footholdId;
         this.foothold = Map.getInstance().data.footholds[this._footholdId];
         this._footholdY = this.foothold == null ? 0 : this.foothold.y1;
         this._noAirCartool = false;
         this.yMinist = Math.min(this._pointFrom.y,this._pointTo.y) - this.h;
         this._yPerTime = (this._pointFrom.y - this.yMinist + this._pointTo.y - this.yMinist) / this._timeDrop;
         x = this._pointFrom.x;
         y = this._pointFrom.y - 15;
         this.contentContainer = new Sprite();
         this.contentContainer.y = 0;
         addChild(this.contentContainer);
         var _loc2_:Graphics = this.contentContainer.graphics;
         if(!this._isShenQi)
         {
            this.drawTransparentLayer(-17,-34,34,34,_loc2_);
         }
         else
         {
            this.drawTransparentLayer(-30,-120,60,120,_loc2_);
         }
         this.render();
         if(!this.touchUp)
         {
            this.contentContainer.addEventListener(MouseEvent.MOUSE_DOWN,this.onDownMe);
            this.contentContainer.addEventListener(MouseEvent.MOUSE_OVER,this.onOverMe);
            this.contentContainer.addEventListener(MouseEvent.MOUSE_OUT,this.ononOutMe);
         }
         else
         {
            mouseChildren = mouseEnabled = false;
         }
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.RANKITEMS;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      public function get isShenQiKufu() : Boolean
      {
         return ItemType.isItemAKuFuShenQi(this._itemid);
      }
      
      public function set picker(param1:AbstractLifeObject) : void
      {
         this._pickerer = param1;
      }
      
      public function get itemObjId() : int
      {
         return this._itemObjId;
      }
      
      public function set nowPickUping(param1:Boolean) : void
      {
         this._nowPickUping = param1;
         if(param1)
         {
            this._pickUpTimeLeft = PICKUP_TIME;
         }
      }
      
      public function get footholdId() : int
      {
         return this._footholdId;
      }
      
      public function get foothodY() : int
      {
         return this._footholdY;
      }
      
      private function ononOutMe(param1:MouseEvent) : void
      {
         this.handleOutMe();
      }
      
      public function get dropFrom() : Point
      {
         return this._pointFrom;
      }
      
      public function get touchUp() : Boolean
      {
         return this._touchUp;
      }
      
      public function get isMeso() : Boolean
      {
         return this._isMeso;
      }
      
      public function get isShenQi() : Boolean
      {
         return this._isShenQi;
      }
      
      public function set ownerCharId(param1:int) : void
      {
         this._ownerCharId = param1;
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      private function onOverMe(param1:MouseEvent) : void
      {
         this.handleOverMe();
      }
      
      public function handleOutMe() : void
      {
         CursorManager.getInstance().hideCursor("PetMonsterMouseOverEffect_Skin");
         this.showOverEffect(false);
      }
      
      public function get dispairEnd() : Boolean
      {
         return this._dispairTimiLeft < 0;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      private function showOverEffect(param1:Boolean) : void
      {
         if(param1)
         {
            this.contentContainer.filters = [new GlowFilter(16777215,1,6,6,5)];
         }
         else
         {
            this.contentContainer.filters = [];
         }
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function get itemid() : int
      {
         return this._itemid;
      }
      
      private function drawTransparentLayer(param1:int, param2:int, param3:int, param4:int, param5:Graphics) : void
      {
         param5.clear();
         param5.beginFill(0,0);
         param5.drawRect(param1,param2,param3,param4);
         param5.endFill();
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function get canPickUp() : Boolean
      {
         return this._notInAirNow && !this._nowPickUping && !this.dispairDirectly;
      }
      
      protected function render() : void
      {
         var _loc1_:uint = 16777215;
         if(this._isMeso)
         {
            this.content = PicTool.getMesoPic(this._itemid);
            if(this.content)
            {
               this.contentContainer.addChild(this.content);
            }
            this.content.x = -15;
            this.content.y = 15;
            if(!this.touchUp)
            {
               this._namePane = new RoleNamePane(_loc1_);
               this._namePane.text = this._itemid + LangUtil.get("CHARACTOR_GOLD_COIN");
               this._namePane.mouseEnabled = this._namePane.mouseChildren = false;
               this._namePane.x = 0;
               this._namePane.y = 30;
               this.contentContainer.addChild(this._namePane);
               this._namePane.visible = false;
            }
         }
         else if(this._isShenQi)
         {
            this.content = PicTool.getShenQiDropUpPic(this._itemid);
            this.content.y = 10;
            _loc1_ = EquipAptitudeType.getEquipColor(EquipAptitudeType.PURPLE);
            this._namePane = new RoleNamePane(_loc1_);
            this._namePane.text = StringTool.getItemString(this._itemid) || "";
            this._namePane.mouseEnabled = this._namePane.mouseChildren = false;
            this._namePane.x = 0;
            this._namePane.y = 27;
            if(this.content)
            {
               this.contentContainer.addChild(this.content);
            }
            this.contentContainer.addChild(this._namePane);
            this._namePane.visible = false;
         }
         else
         {
            this.content = PicTool.getItemPic(this._itemid);
            this.content.x = -this.content.width / 2;
            this.content.y = -this.content.height / 2;
            if(ItemType.isItemAZhuangBei(this._itemid))
            {
               switch(this._equipAptitude)
               {
                  case EquipAptitudeType.BLUE:
                  case EquipAptitudeType.GREEN:
                  case EquipAptitudeType.PURPLE:
                     _loc1_ = EquipAptitudeType.getEquipColor(this._equipAptitude);
                     this.content.filters = [new GlowFilter(_loc1_,0.6)];
               }
            }
            if(!this.touchUp)
            {
               this._namePane = new RoleNamePane(_loc1_);
               this._namePane.text = StringTool.getItemString(this._itemid) || "";
               this._namePane.mouseEnabled = this._namePane.mouseChildren = false;
               this._namePane.x = 0;
               this._namePane.y = 34;
               this._namePane.visible = false;
               this.contentContainer.addChild(this._namePane);
            }
            if(this.content)
            {
               this.contentContainer.addChild(this.content);
            }
         }
      }
      
      private function onDownMe(param1:MouseEvent) : void
      {
         API.dropItemHandler.gotoPickUpItem(this);
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:Number = Number(NaN);
         var _loc3_:Boolean = false;
         if(!this._notInAirNow)
         {
            if(Boolean(this._namePane) && this._namePane.visible)
            {
               this._namePane.visible = false;
            }
            this._pastTime += param1;
            if(this._pastTime > this._timeDrop)
            {
               this._notInAirNow = true;
               x = this._pointTo.x;
               y = this._pointTo.y;
               y = this._pointTo.y - 15;
               this._pastTime += this._upDownRnd;
               this.contentContainer.rotation = 0;
            }
            else
            {
               x = this._pointFrom.x + (this._pointTo.x - this._pointFrom.x) * (this._pastTime * 1 / this._timeDrop);
               y = this._pointFrom.y - this._yPerTime * this._pastTime;
               if(y < this.yMinist)
               {
                  y = this.yMinist + (this.yMinist - y);
               }
               if(!this._isMeso)
               {
                  this.contentContainer.rotation += this._rotationSpeed * param1 / 1000;
               }
            }
            if(this._itemBuble)
            {
               this._itemBuble.tick(param1);
            }
            this.content.tick(param1);
         }
         else if(this.dispairDirectly)
         {
            if(Boolean(this._namePane) && this._namePane.visible)
            {
               this._namePane.visible = false;
            }
            this._dispairTimiLeft -= param1;
            this.alpha = Math.max(this._dispairTimiLeft / DISPAIR_TIME,0.3);
            if(this._itemBuble)
            {
               this._itemBuble.tick(param1);
            }
            if(this.content is FrameQueueAnimation)
            {
               (this.content as FrameQueueAnimation).tick(param1);
            }
         }
         else if(this._nowPickUping)
         {
            if(Boolean(this._namePane) && this._namePane.visible)
            {
               this._namePane.visible = false;
            }
            this._pickUpTimeLeft -= param1;
            this.alpha = Math.max(this._pickUpTimeLeft / PICKUP_TIME,0.3);
            this.y = this._pointTo.y - (PICKUP_TIME - this._pickUpTimeLeft) * 80 / PICKUP_TIME;
            if(this.y < this._pointTo.y - 50)
            {
               this.y = this._pointTo.y - 50 + (this._pointTo.y - 50 - this.y);
            }
            _loc2_ = this._pointTo.x;
            if(this._pickerer)
            {
               _loc2_ = this._pickerer.x;
            }
            this.x += Math.min(_loc2_ - x,200 * param1 / 1000);
            if(this._itemBuble)
            {
               this._itemBuble.tick(param1);
            }
            this.content.tick(param1);
         }
         else
         {
            _loc3_ = DisplayUtil.outOfStage(this,false);
            if(_loc3_)
            {
               if(this.inLayerNow)
               {
                  ALayerManager.getInstance().removeChild(this);
               }
            }
            else
            {
               if(Boolean(this._namePane) && !this._namePane.visible)
               {
                  this._namePane.visible = true;
               }
               if(!this.inLayerNow)
               {
                  ALayerManager.getInstance().addChild(ALayerManager.getInstance().getALayer(this.footholdIndex),this);
               }
               this._pastTime += param1;
               while(this._pastTime > 2 * Math.PI * 300)
               {
                  this._pastTime -= 2 * Math.PI * 300;
               }
               this.contentContainer.y = Math.floor(3 * Math.sin(this._pastTime / 300));
               if(this._itemBuble)
               {
                  this._itemBuble.tick(param1);
               }
               this.content.tick(param1);
            }
         }
      }
      
      public function get footholdIndex() : int
      {
         return this.foothold == null ? 7 : this.foothold.index1;
      }
      
      public function get ownerCharId() : int
      {
         return this._ownerCharId;
      }
      
      public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         var _loc3_:Point = this.contentContainer.globalToLocal(new Point(param1,param2));
         if(!this._isShenQi)
         {
            return _loc3_.x <= 20 && _loc3_.x >= -20 && _loc3_.y >= -34 && _loc3_.y <= 15;
         }
         return _loc3_.x <= 30 && _loc3_.x >= -30 && _loc3_.y >= -120 && _loc3_.y <= 15;
      }
      
      public function touchPlayerNow() : Boolean
      {
         var _loc1_:Point = new Point(API.player.x - x,API.player.y - y);
         var _loc2_:Rectangle = API.player.touchUpRect;
         _loc2_.x += _loc1_.x;
         _loc2_.y += _loc1_.y;
         return _loc2_.intersects(this.itemTouchRect);
      }
      
      public function get pickupEnd() : Boolean
      {
         return this._pickUpTimeLeft < 0;
      }
      
      public function set noAirCartool(param1:Boolean) : void
      {
         this._noAirCartool = param1;
         this._timeDrop = 0;
      }
      
      public function get dropTo() : Point
      {
         return this._pointTo;
      }
      
      public function handleOverMe() : void
      {
         CursorManager.getInstance().showCursor("PetMonsterMouseOverEffect_Skin");
         this.showOverEffect(true);
      }
      
      public function get equipAptitude() : int
      {
         return this._equipAptitude;
      }
   }
}

