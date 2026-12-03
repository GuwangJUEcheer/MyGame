package com.mxw.uifl.controls.component
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IButton;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.EquipStrengthIcon;
   import com.mxw.uifl.controls.equip.ItemDropBox;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class SimpleItemCell extends MUIComponent implements IButton
   {
      
      protected var _itemData:ItemData;
      
      private var _tooltip:MToolTip;
      
      protected var _dropItemFun:Function;
      
      private var crashTimeMc:Sprite;
      
      private var mythRainbowGlow:Sprite;
      
      private var _showCount:Boolean;
      
      private var _showBingIcon:Boolean;
      
      protected var _icon:DisplayObject;
      
      private var equipAnimationF:MovieClip;
      
      private var strengthIcon:EquipStrengthIcon;
      
      private var lockedIcon:Sprite;
      
      public var countLabel:MLabel;
      
      public var position:int;
      
      public var nameField:MLabel;
      
      private var _clickFun:Function;
      
      private var inlayIcon:EquipStrengthIcon;
      
      private var aptitudeIcon:Sprite;
      
      public function SimpleItemCell(param1:Boolean = true, param2:Boolean = false)
      {
         this._showCount = param1;
         this._showBingIcon = param2;
         super();
         mouseEnabled = true;
         mouseChildren = false;
      }
      
      public function set dropItemFun(param1:Function) : void
      {
         this._dropItemFun = param1;
         if(this._dropItemFun != null)
         {
            addEventListener(MouseEvent.MOUSE_UP,this.dropItemHandler);
         }
         else
         {
            removeEventListener(MouseEvent.MOUSE_UP,this.dropItemHandler);
         }
      }
      
      private function onDatReady(param1:Event) : void
      {
         if(this._itemData)
         {
            this._itemData.removeEventListener(ItemData.COMPELTE,this.onDatReady);
            this.showIcon();
         }
      }
      
      public function setIcon(param1:MovieClip) : void
      {
         this.hideIcon();
         if(param1)
         {
            this._icon = param1;
            addChildAt(this._icon,1);
            this._icon.x = (_width - this._icon.width) / 2;
            this._icon.y = (_height - this._icon.height) / 2;
         }
      }
      
      protected function dropItemHandler(param1:MouseEvent) : void
      {
         var _loc2_:DragManager = DragManager.getInstance();
         if(_loc2_.dragData && _loc2_.dragSource == DragManager.ITEM_WINDOW && this._dropItemFun != null)
         {
            this._dropItemFun(_loc2_.dragData,this);
            CallaterManager.callater(this.removeProxy);
         }
      }
      
      protected function clickItemHandler(param1:MouseEvent) : void
      {
         if(this._itemData && this._clickFun != null && DragManager.getInstance().dragData == null)
         {
            this._clickFun(this._itemData);
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = new MGrid_background();
         setSize(_loc1_.width,_loc1_.height);
         setSkin(MGrid_background);
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,_width,_height);
         graphics.endFill();
         this.countLabel = new MGlowLabel();
         this.countLabel.color = 16777215;
         this.countLabel.setSize(40,20);
         this.countLabel.setPosition(0,20);
         this.countLabel.adjustContent = false;
         this.countLabel.enableScrollText = false;
         this.countLabel.showTip = false;
         this.countLabel.align = "right";
         this.countLabel.visible = this._showCount;
         addChild(this.countLabel);
         this.nameField = new MLabel();
         this.nameField.color = UIConfig.UI_ORANGE;
         this.nameField.setSize(background.width,20);
         this.nameField.setPosition(0,8);
         this.nameField.adjustContent = false;
         this.nameField.align = "center";
         addChild(this.nameField);
         this.nameField.mouseChildren = false;
         this.nameField.mouseEnabled = false;
      }
      
      protected function showIcon() : void
      {
         this.hideIcon();
         this._icon = PicTool.getItemPic(this._itemData.id,PicTool.ICON);
         if(this._icon)
         {
            addChildAt(this._icon,1);
            this._icon.x = Math.round((_width - this._icon.width) / 2);
            this._icon.y = Math.round((_height - this._icon.height) / 2);
            if(this._itemData.hasOwnProperty("aptitude"))
            {
               this.aptitudeIcon = EquipAptitudeUtil.createAptitudeIconByItem(this._itemData);
            }
            if(this.aptitudeIcon)
            {
               this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
               this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
               addChild(this.aptitudeIcon);
            }
            if(this._itemData.hasOwnProperty("aptitude"))
            {
               this.equipAnimationF = EquipAptitudeUtil.createEquipAnimationByItem(this._itemData);
            }
            if(this.equipAnimationF)
            {
               this.equipAnimationF.x = this.equipAnimationF.y = 3;
               this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
               addChild(this.equipAnimationF);
            }
            if(this._showBingIcon)
            {
               if(!this._itemData.canTrade)
               {
                  this.lockedIcon = new LockedIcon();
                  this.lockedIcon.x = 3;
                  this.lockedIcon.y = 40 - this.lockedIcon.height - 3;
                  addChild(this.lockedIcon);
               }
            }
            else if(this._itemData.hasOwnProperty("strengthLevel"))
            {
               this.strengthIcon = new EquipStrengthIconF();
               this.strengthIcon.setStrengthInfo(this._itemData.strengthLevel,ItemType.isItemAKunChong(this._itemData.id));
               this.strengthIcon.x = -2;
               this.strengthIcon.y = 26;
               addChild(this.strengthIcon);
            }
            if(this._itemData.hasOwnProperty("inlayList") && EquipStrengthIcon.isShowGoldIcon(this._itemData.inlayList) && ItemFactory.isItemAYuLian(this._itemData.id) == false)
            {
               this.inlayIcon = new EquipStrengthIconF();
               this.inlayIcon.setInlayInfo();
               this.inlayIcon.x = 26;
               this.inlayIcon.y = 26;
               addChild(this.inlayIcon);
            }
            if(this._itemData.hasOwnProperty("crashTime") && this._itemData.crashTime > 0)
            {
               this.crashTimeMc = BaseUtil.getImageText(CN.PET_EQPBROKENF) as Sprite;
               this.crashTimeMc.mouseChildren = this.crashTimeMc.mouseEnabled = false;
               this.crashTimeMc.x = 0;
               this.crashTimeMc.y = 0;
               addChild(this.crashTimeMc);
            }
            this._tooltip = MToolTipItem.createToolTip(PopUpMananger.stage,this,this._itemData);
         }
      }
      
      public function get itemData() : ItemData
      {
         return this._itemData;
      }
      
      public function setToolTip(param1:MToolTip) : void
      {
         if(this._tooltip)
         {
            this._tooltip.removeTip();
         }
         this._tooltip = param1;
      }
      
      protected function removeProxy() : void
      {
         DragManager.getInstance().removeDragDataProxy();
      }
      
      public function destroy() : void
      {
         this._itemData = null;
         this._dropItemFun = null;
         this._clickFun = null;
         this.hideIcon();
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function set label(param1:String) : void
      {
         if(param1 != null)
         {
            this.countLabel.text = param1;
         }
      }
      
      public function set clickFun(param1:Function) : void
      {
         this._clickFun = param1;
         if(this._clickFun != null)
         {
            addEventListener(MouseEvent.CLICK,this.clickItemHandler);
         }
         else
         {
            removeEventListener(MouseEvent.CLICK,this.clickItemHandler);
         }
      }
      
      public function set itemData(param1:ItemData) : void
      {
         var _loc2_:* = null;
         var _loc3_:ItemData = null;
         var _loc4_:Boolean = parent is ItemDropBox && ItemDropBox(parent).itemCell == this;
         if(_loc4_ && this._itemData && (!param1 || this._itemData.position != param1.position))
         {
            _loc2_ = API.ui.content.itemFrame;
            _loc3_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(this._itemData.position,0));
            if(_loc2_ && _loc3_ && this._itemData.position > 0)
            {
               _loc2_.setSingleData(_loc3_);
            }
         }
         this._itemData = param1;
         if(this._itemData)
         {
            if(this._itemData.isDatReady)
            {
               this.showIcon();
            }
            else
            {
               this.hideIcon();
               this._itemData.addEventListener(ItemData.COMPELTE,this.onDatReady);
            }
            this.nameField.visible = false;
            if(_loc4_ && this._itemData.position > 0)
            {
               _loc2_ = API.ui.content.itemFrame;
               if(_loc2_)
               {
                  _loc2_.clearSlot(this._itemData.position);
               }
            }
         }
         else
         {
            this.hideIcon();
            this.nameField.visible = true;
         }
      }
      
      override public function set enabled(param1:Boolean) : void
      {
         super.enabled = param1;
         buttonMode = useHandCursor = param1;
         graphics.clear();
         if(!this._itemData)
         {
            return;
         }
         if(param1)
         {
            graphics.beginFill(16711935);
         }
         else
         {
            graphics.beginFill(255);
         }
         graphics.drawRect(0,0,width,height);
         graphics.endFill();
      }
      
      public function hideIcon() : void
      {
         this.countLabel.text = " ";
         if(Boolean(this._icon) && Boolean(this._icon.parent))
         {
            removeChild(this._icon);
         }
         this._icon = null;
         if(Boolean(this.aptitudeIcon) && Boolean(this.aptitudeIcon.parent))
         {
            removeChild(this.aptitudeIcon);
            this.aptitudeIcon = null;
         }
         if(Boolean(this.strengthIcon) && Boolean(this.strengthIcon.parent))
         {
            removeChild(this.strengthIcon);
            this.strengthIcon = null;
         }
         if(Boolean(this.inlayIcon) && Boolean(this.inlayIcon.parent))
         {
            removeChild(this.inlayIcon);
            this.inlayIcon = null;
         }
         if(Boolean(this.equipAnimationF) && Boolean(this.equipAnimationF.parent))
         {
            removeChild(this.equipAnimationF);
            this.equipAnimationF = null;
         }
         if(Boolean(this.mythRainbowGlow) && Boolean(this.mythRainbowGlow.parent))
         {
            if(this.mythRainbowGlow is ZBLingHuaBreathGlowF)
            {
               this.mythRainbowGlow.dispose();
            }
            removeChild(this.mythRainbowGlow);
            this.mythRainbowGlow = null;
         }
         if(Boolean(this.crashTimeMc) && Boolean(this.crashTimeMc.parent))
         {
            removeChild(this.crashTimeMc);
            this.crashTimeMc = null;
         }
         if(Boolean(this.lockedIcon) && contains(this.lockedIcon))
         {
            removeChild(this.lockedIcon);
            this.lockedIcon = null;
         }
         if(this._tooltip)
         {
            this._tooltip.removeTip();
         }
         this._tooltip = null;
      }
   }
}

