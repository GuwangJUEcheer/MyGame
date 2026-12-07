package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.tips.MToolTipLunHuiYanSkill;
   import com.mxw.uifl.base.controls.tips.MToolTipSkill;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.SkillUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class SkillCell extends MCell
   {
      
      private var _isLunHuiYanSkill:Boolean;
      
      private var _iconPlus:Sprite;
      
      public var floorText:TextField;
      
      public var isShowIcon:Boolean = true;
      
      private var _iconRight:Sprite;
      
      protected var dragManager:DragManager = DragManager.getInstance();
      
      public var selectedBackground:Sprite;
      
      public var background:Sprite;
      
      private var _dragEnabled:Boolean;
      
      public var isMySkill:Boolean = true;
      
      public function SkillCell()
      {
         super();
         this.init();
      }
      
      private function removeCharSkillData() : void
      {
         value = null;
         this.floorText.text = "";
         buttonMode = false;
         this.removeIconRight();
         this.removeIconPlus();
         this.removeToolTip();
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         this.dragManager.createDragDataProxy(stage,param1.currentTarget.icon,param1.currentTarget.getCellValue(),DragManager.SKILL_WINDOW);
         param1.currentTarget.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function set selected(param1:Boolean) : void
      {
         this.selectedBackground.visible = param1;
      }
      
      private function removeIconRight() : void
      {
         if(this._iconRight)
         {
            removeChild(this._iconRight);
            this._iconRight = null;
         }
      }
      
      public function removeAllData() : void
      {
         value = null;
         this.removeData();
      }
      
      public function refreshUpgradeState() : void
      {
         var _loc1_:int = 0;
         if(value)
         {
            _loc1_ = value.upgradeReqTotalBreath - value.upgradeCurrentBreath;
            if(value.floor > 0 && value.floor < 100 && API.dataCenter.stats.level >= value.upgradeReqLevel && API.dataCenter.cocoNuts >= value.upgradeReqCoin && API.dataCenter.stats.zq >= _loc1_)
            {
               this.setCanUpgrade(true);
               return;
            }
         }
         this.removeIconPlus();
      }
      
      override public function removeData() : void
      {
         if(Boolean(icon) && contains(icon))
         {
            removeChild(icon);
            icon = null;
         }
         this.floorText.text = "";
         buttonMode = false;
         this.removeIconRight();
         this.removeIconPlus();
         this.removeToolTip();
         removeEventListener(MouseEvent.ROLL_OVER,this.__onRollOver);
         removeEventListener(MouseEvent.ROLL_OUT,this.__onRollOut);
      }
      
      override protected function downHandler(param1:MouseEvent) : void
      {
         var _loc2_:MSpriteEvent = new MSpriteEvent(MSpriteEvent.MSPRITE_DOWN);
         dispatchEvent(_loc2_);
      }
      
      private function init() : void
      {
         this.selectedBackground.visible = false;
         this.selectedBackground.mouseChildren = this.selectedBackground.mouseEnabled = this.floorText.mouseEnabled = this.floorText.mouseWheelEnabled = false;
         this.floorText.text = "0";
         this.floorText.autoSize = TextFieldAutoSize.LEFT;
         this.floorText.width = 50;
         this.floorText.filters = BaseUtil.getGlowFilter();
      }
      
      private function removeIconPlus() : void
      {
         if(this._iconPlus)
         {
            removeChild(this._iconPlus);
            this._iconPlus = null;
         }
      }
      
      public function set isLunHuiYanSkill(param1:Boolean) : void
      {
         this._isLunHuiYanSkill = param1;
      }
      
      public function set dragEnabled(param1:Boolean) : void
      {
         this._dragEnabled = param1;
         if(this._dragEnabled)
         {
            addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onDownCell);
            addEventListener(MSpriteEvent.MSPRITE_UP,this.onUpCell);
            addEventListener(MSpriteEvent.MSPRITE_OUT,this.onOutCell);
         }
      }
      
      public function setCanStudy(param1:Boolean) : void
      {
         value.isCanStudy = param1;
         if(param1 && this.isMySkill)
         {
            if(!this._iconRight && this.isShowIcon)
            {
               this._iconRight = new SkillRightPicF();
               this._iconRight.mouseChildren = this._iconRight.mouseEnabled = false;
               this._iconRight.x = 4;
               this._iconRight.y = this.background.height - this._iconRight.height - 4;
               addChild(this._iconRight);
            }
         }
         else
         {
            this.removeIconRight();
         }
      }
      
      public function setCellPetValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            buttonMode = true;
            value = param1;
            icon = PicTool.getPetSkillPic(param1.id);
            icon.x = icon.y = 3;
            addChildAt(icon,getChildIndex(this.floorText));
            this.floorText.text = param1.floor;
            itemTooltip = MToolTipSkill.createToolTip(stage,this,param1,MToolTipSkill.SKILL_TYPE_PET);
            addEventListener(MouseEvent.ROLL_OVER,this.__onRollOver,false,0,true);
            addEventListener(MouseEvent.ROLL_OUT,this.__onRollOut,false,0,true);
         }
      }
      
      private function __onRollOver(param1:MouseEvent) : void
      {
         if(this.isLunHuiYanSkill)
         {
            return;
         }
         filters = BaseUtil.getLightFilter();
      }
      
      public function setFloorTextVisible(param1:Boolean) : void
      {
         this.floorText.visible = param1;
      }
      
      public function updateCellValue(param1:*) : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         this.removeToolTip();
         if(param1)
         {
            value = param1;
            if(!this.isLunHuiYanSkill)
            {
               _loc2_ = param1.floor;
               _loc3_ = int(API.dataCenter.getAddedSkillLevel(param1.id));
               if(param1.floor > 0 && _loc3_ > 0 && this.isMySkill)
               {
                  _loc2_ += "+" + _loc3_;
               }
               this.floorText.text = _loc2_;
               itemTooltip = MToolTipSkill.createToolTip(stage,this,param1,MToolTipSkill.SKILL_TYPE_PLAYER);
               this.setCanStudy(param1.floor == 0 && Boolean(param1.isCanStudy));
               this.refreshUpgradeState();
            }
            else
            {
               itemTooltip = MToolTipLunHuiYanSkill.createToolTip(stage,this,param1,MToolTipLunHuiYanSkill.SKILL_TYPE_PLAYER);
            }
         }
      }
      
      private function onDownCell(param1:MSpriteEvent) : void
      {
         var _loc2_:Object = param1.currentTarget.getCellValue();
         if(_loc2_)
         {
            if(this.isLunHuiYanSkill)
            {
               if(this.dragManager.dragData == null && _loc2_.type == SkillUtil.TYPE_ACTIVE && Boolean(param1.currentTarget.isMySkill))
               {
                  param1.currentTarget.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
               }
            }
            else if(this.dragManager.dragData == null && _loc2_.type == SkillUtil.TYPE_ACTIVE && _loc2_.floor > 0 && Boolean(param1.currentTarget.isMySkill))
            {
               param1.currentTarget.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
            }
         }
      }
      
      private function __onRollOut(param1:MouseEvent) : void
      {
         if(this.isLunHuiYanSkill)
         {
            return;
         }
         filters = null;
      }
      
      public function get isLunHuiYanSkill() : Boolean
      {
         return this._isLunHuiYanSkill;
      }
      
      override public function setCellValue(param1:*) : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         this.removeCharSkillData();
         if(param1)
         {
            buttonMode = true;
            value = param1;
            if(!this.isLunHuiYanSkill)
            {
               _loc2_ = param1.floor;
               _loc3_ = int(API.dataCenter.getAddedSkillLevel(param1.id));
               if(param1.floor > 0 && _loc3_ > 0 && this.isMySkill)
               {
                  _loc2_ += "+" + _loc3_;
               }
               this.floorText.text = _loc2_;
               this.setCanStudy(param1.floor == 0 && Boolean(param1.isCanStudy));
               this.refreshUpgradeState();
            }
            if(this.isLunHuiYanSkill)
            {
               itemTooltip = MToolTipLunHuiYanSkill.createToolTip(stage,this,value,MToolTipLunHuiYanSkill.SKILL_TYPE_PLAYER);
            }
            else
            {
               itemTooltip = MToolTipSkill.createToolTip(stage,this,value,MToolTipSkill.SKILL_TYPE_PLAYER);
            }
         }
      }
      
      public function setSkillIcon() : void
      {
         if(value)
         {
            icon = PicTool.getSkillPic(value.id);
            icon.x = icon.y = 3;
            addChildAt(icon,getChildIndex(this.floorText));
            addEventListener(MouseEvent.ROLL_OVER,this.__onRollOver,false,0,true);
            addEventListener(MouseEvent.ROLL_OUT,this.__onRollOut,false,0,true);
         }
      }
      
      private function onOutCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function get dragEnabled() : Boolean
      {
         return this._dragEnabled;
      }
      
      public function get iconRight() : Sprite
      {
         return this._iconRight;
      }
      
      public function get iconPlus() : Sprite
      {
         return this._iconPlus;
      }
      
      public function setCanUpgrade(param1:Boolean) : void
      {
         if(param1 && this.isMySkill)
         {
            if(!this._iconPlus && this.isShowIcon)
            {
               this._iconPlus = new SkillPlusPicF();
               this._iconPlus.mouseChildren = this._iconPlus.mouseEnabled = false;
               this._iconPlus.x = this._iconPlus.y = 4;
               addChild(this._iconPlus);
            }
         }
         else
         {
            this.removeIconPlus();
         }
      }
      
      private function onUpCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(this.dragManager.dragData)
         {
            this.dragManager.removeDragDataProxy();
         }
      }
      
      private function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
   }
}

