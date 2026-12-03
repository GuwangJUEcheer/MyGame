package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.KeyManager;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.enums.Action;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.EquipStrengthIconCount;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.cell.EquipmentWindowCell;
   import com.mxw.uifl.controls.cell.ShenQiCell;
   import com.mxw.uifl.controls.lingQi.LingQiCell;
   import com.mxw.uifl.controls.renJu.RenJuCell;
   import com.mxw.uifl.events.CharWindowEvent;
   import com.mxw.uifl.events.ItemEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.ui.Mouse;
   import flash.utils.Dictionary;
   
   public class EquipPane extends Sprite
   {
      
      private static const CHAR_WIDTH:Number = 146;
      
      private static const CHAR_HEIGHT:Number = 208;
      
      private static const PREVIEW_CHAR_X:Number = CHAR_WIDTH >> 1;
      
      private static const PREVIEW_CHAR_Y:Number = CHAR_HEIGHT - 35;
      
      private static const MENU_CHANGE_LINGQI_FACE:String = "改变外观";
      
      private static const MENU_YATA_FIRE:String = "切换为火抗";
      
      private static const MENU_YATA_WATER:String = "切换为水抗";
      
      private static const MENU_YATA_THUNDER:String = "切换为雷抗";
      
      private static const MENU_YATA_WIND:String = "切换为风抗";
      
      public var cell10:EquipmentWindowCell;
      
      public var cell12:EquipmentWindowCell;
      
      public var cell14:EquipmentWindowCell;
      
      public var cell11:EquipmentWindowCell;
      
      public var cell13:EquipmentWindowCell;
      
      private var huiZhangDic:Dictionary;
      
      public var cell1:EquipmentWindowCell;
      
      public var cell2:EquipmentWindowCell;
      
      public var cell3:EquipmentWindowCell;
      
      public var cell4:EquipmentWindowCell;
      
      public var cell5:EquipmentWindowCell;
      
      public var cell6:EquipmentWindowCell;
      
      public var cell0:EquipmentWindowCell;
      
      public var cell8:EquipmentWindowCell;
      
      public var cell9:EquipmentWindowCell;
      
      public var strengthIcon2:EquipStrengthIconCount;
      
      public var strengthIcon3:EquipStrengthIconCount;
      
      private var fullStarCount:int;
      
      private var _isMyself:Boolean;
      
      public var charBackground:Sprite;
      
      public var cell7:EquipmentWindowCell;
      
      public var strengthIcon1:EquipStrengthIconCount;
      
      public var seriesEquipFullStarIcon:Sprite;
      
      public var seriesEquipPurpleIcon:Sprite;
      
      public var seriesEquipFullStoneIcon:Sprite;
      
      private var popupMenu:MPopupMenu;
      
      private var shenqiDic:Dictionary;
      
      private var dragModel:DragManager;
      
      public var seriesEquipSameStageIcon:Sprite;
      
      private var seriesEquipEffectsNext:Array;
      
      private var myImgChar:CharacterSprite;
      
      private var currentCell:*;
      
      private var mySprite:Sprite;
      
      private var fullStoneCount:int;
      
      private var seriesEquipIcons:Array;
      
      private var purpleCount:int;
      
      private var sameStageCount:int = 1;
      
      private var cellDic:Dictionary;
      
      private var seriesEquipEffects:Array;
      
      private var hunjieDic:Dictionary;
      
      private var seriesEquipTooltips:Array;
      
      private var lingQiDic:Dictionary;
      
      private var renJuDic:Dictionary;
      
      public var huizhangCell:EquipmentWindowCell;
      
      public function EquipPane()
      {
         super();
         this.init();
         this.setupMouseEvents();
         this.setShenQiMouseEvt();
         this.setLingQiMouseEvt();
         this.setRenJuMouseEvt();
      }
      
      public function setOtherImgChar(param1:int) : void
      {
         this._isMyself = false;
         this.clearPreviewChar();
         this.myImgChar = API.characterHandler.getCharAliveLookJustFace(param1) as CharacterSprite;
         this.preparePreviewChar();
         this.myImgChar.x = PREVIEW_CHAR_X;
         this.myImgChar.y = PREVIEW_CHAR_Y;
         this.mySprite.addChild(this.myImgChar);
      }
      
      private function createShenQiCell() : void
      {
         var _loc2_:ShenQiCell = null;
         var _loc3_:int = 0;
         var _loc1_:int = 2;
         _loc3_ = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new ShenQiCell();
            _loc2_.y = this.cell12.y;
            _loc2_.visible = false;
            _loc2_.part = EqpData.SHENQI_PARTS[_loc3_];
            this.shenqiDic[EqpData.SHENQI_PARTS[_loc3_]] = _loc2_;
            addChild(_loc2_);
            this.setShenQiCellXY(EqpData.SHENQI_PARTS[_loc3_]);
            _loc3_++;
         }
      }
      
      private function init() : void
      {
         var _loc2_:EquipmentWindowCell = null;
         this.charBackground = new UISwfMovieClipAgent("UISwf_Char_EquipFront_background",true).mcIgnoreLoading;
         this.charBackground.x = 43;
         addChildAt(this.charBackground,1);
         this.cellDic = new Dictionary();
         this.shenqiDic = new Dictionary();
         this.hunjieDic = new Dictionary();
         this.huiZhangDic = new Dictionary();
         this.lingQiDic = new Dictionary();
         this.renJuDic = new Dictionary();
         this.strengthIcon1 = new EquipStrengthIconCountF();
         this.strengthIcon1.x = 103;
         this.strengthIcon1.y = 192;
         addChild(this.strengthIcon1);
         this.strengthIcon2 = new EquipStrengthIconCountF();
         this.strengthIcon2.x = 133;
         this.strengthIcon2.y = 192;
         addChild(this.strengthIcon2);
         this.strengthIcon3 = new EquipStrengthIconCountF();
         this.strengthIcon3.x = 163;
         this.strengthIcon3.y = 192;
         addChild(this.strengthIcon3);
         this.strengthIcon1.visible = this.strengthIcon2.visible = this.strengthIcon3.visible = false;
         this.mySprite = new Sprite();
         this.mySprite.x = this.charBackground.x;
         this.mySprite.y = this.charBackground.y;
         addChildAt(this.mySprite,2);
         this.createHuiZhangCell();
         var _loc1_:int = 14;
         var _loc3_:int = 0;
         while(_loc3_ <= _loc1_)
         {
            if(_loc3_ <= 13)
            {
               _loc2_ = getChildByName("cell" + _loc3_) as EquipmentWindowCell;
            }
            else if(_loc3_ == 14)
            {
               _loc2_ = this.huizhangCell;
            }
            _loc2_.part = EqpData.EQUIP_PARTS[_loc3_];
            _loc2_.equipNameText.text = EqpData.EQUIP_NAMES[_loc3_];
            this.cellDic[EqpData.EQUIP_PARTS[_loc3_]] = _loc2_;
            _loc3_++;
         }
         this.dragModel = DragManager.getInstance();
         this.seriesEquipIcons = [this.seriesEquipSameStageIcon,this.seriesEquipPurpleIcon,this.seriesEquipFullStarIcon,this.seriesEquipFullStoneIcon];
         this.seriesEquipTooltips = [];
         this.createShenQiCell();
         this.createHunjieCell();
         this.createLingQiCell();
         this.createRenJuCell();
      }
      
      private function onItemClick(param1:Event) : void
      {
         if(KeyManager.getInstance().isDown(KeyCode.KEY_CONTROL) && Boolean(param1.target.getCellValue()))
         {
            API.ui.content.chatPane.insertShowItem(param1.target.getCellValue());
         }
         if(this.dragModel.dragData == null && Boolean(param1.target.getCellValue()))
         {
            if(param1.target is ShenQiCell)
            {
               this.popupMenu = new MPopupMenu([CN.XIE_XIA,CN.MENU_FADAOLIAOTIANKUANG]);
               this.currentCell = param1.target as ShenQiCell;
            }
            else if(param1.target is LingQiCell)
            {
               this.currentCell = param1.target as LingQiCell;
               if(param1.target.getCellValue().id == 20200001)
               {
                  this.popupMenu = new MPopupMenu([CN.XIE_XIA,CN.MENU_FADAOLIAOTIANKUANG,MENU_CHANGE_LINGQI_FACE]);
               }
               else
               {
                  this.popupMenu = new MPopupMenu([CN.XIE_XIA,CN.MENU_FADAOLIAOTIANKUANG]);
               }
            }
            else if(param1.target is RenJuCell)
            {
               this.currentCell = param1.target as RenJuCell;
               if(param1.target.getCellValue().id == 65000001 || param1.target.getCellValue().id == 65000002)
               {
                  this.popupMenu = new MPopupMenu([CN.XIE_XIA,CN.MENU_FADAOLIAOTIANKUANG,MENU_YATA_FIRE,MENU_YATA_WATER,MENU_YATA_THUNDER,MENU_YATA_WIND]);
               }
               else
               {
                  this.popupMenu = new MPopupMenu([CN.XIE_XIA,CN.MENU_FADAOLIAOTIANKUANG]);
               }
            }
            else
            {
               this.popupMenu = new MPopupMenu([CN.XIE_XIA,CN.MENU_FADAOLIAOTIANKUANG]);
               this.currentCell = param1.target as EquipmentWindowCell;
            }
            this.popupMenu.x = param1.target.x + 20;
            this.popupMenu.y = param1.target.y + 20;
            addChild(this.popupMenu);
            this.popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onClickPopupMenu);
         }
      }
      
      public function setShenqiData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         this.removeShenqiCellData();
         for each(_loc3_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
            if(this.shenqiDic[_loc2_])
            {
               this.shenqiDic[_loc2_].visible = true;
               this.shenqiDic[_loc2_]._isMyself = this._isMyself;
               this.shenqiDic[_loc2_].setCellValue(_loc3_);
               this.setShenQiCellXY(_loc2_);
            }
         }
      }
      
      private function unequip(param1:Object, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:CharWindowEvent = null;
         if(this.dragModel.dragData == null && Boolean(param1))
         {
            _loc3_ = int(API.dataCenter.getBagEmptyPositionById(param1.id));
            if(_loc3_ > 0)
            {
               _loc4_ = new CharWindowEvent(CharWindowEvent.UNEQUIP);
               _loc4_.src = param2;
               _loc4_.dst = _loc3_;
               EventManager.dispatchEvent(_loc4_);
            }
            else
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
            }
         }
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         this.removeCellData();
         for each(_loc3_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
            if(this.cellDic[_loc2_])
            {
               this.cellDic[_loc2_]._isMyself = this._isMyself;
               this.cellDic[_loc2_].setCellValue(_loc3_);
               this.cellDic[_loc2_].visible = true;
            }
         }
         this.setSeriesIcon(param1);
      }
      
      public function clearSlotHunjie(param1:int) : void
      {
         this.hunjieDic[param1].visible = false;
         this.hunjieDic[param1].removeData();
         this.setHunjieXY();
      }
      
      private function removeHuiZhangCellData() : void
      {
         var _loc1_:EquipmentWindowCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.huiZhangDic)
         {
            _loc1_ = this.hunjieDic[_loc2_];
            _loc1_.removeData();
         }
      }
      
      public function setSingleData(param1:Object) : void
      {
         var _loc2_:Dictionary = this.cellDic;
         this.cellDic[param1.position]._isMyself = this._isMyself;
         this.cellDic[param1.position].setCellValue(param1);
         this.setSeriesIcon();
      }
      
      public function setMyImgChar(param1:int) : void
      {
         this._isMyself = true;
         this.clearPreviewChar();
         if(param1 == API.dataCenter.stats.id)
         {
            this.myImgChar = API.characterHandler.getCharAliveLookJustFace(API.dataCenter.stats.face) as CharacterSprite;
            this.myImgChar.setAction(Action.stand);
            this.myImgChar.render();
            this.myImgChar.play();
            this.preparePreviewChar();
         }
         this.myImgChar.x = PREVIEW_CHAR_X;
         this.myImgChar.y = PREVIEW_CHAR_Y;
         this.mySprite.addChild(this.myImgChar);
         this.mySprite.mouseEnabled = this.mySprite.mouseChildren = false;
      }
      
      private function onItemDoubleClick(param1:Event) : void
      {
         if(param1.target is RenJuCell && param1.target.getCellValue() && (param1.target.getCellValue().id == 65000001 || param1.target.getCellValue().id == 65000002))
         {
            API.client.requestRenJuResistance(0);
            return;
         }
         this.unequip(param1.target.getCellValue(),param1.target.part);
      }
      
      private function removeShenqiCellData() : void
      {
         var _loc1_:ShenQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.shenqiDic)
         {
            _loc1_ = this.shenqiDic[_loc2_];
            _loc1_.visible = false;
            _loc1_.removeData();
         }
      }
      
      private function createLingQiCell() : void
      {
         var _loc2_:LingQiCell = null;
         var _loc1_:int = int(EqpData.LINGQI_PARTS.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new LingQiCell();
            _loc2_.x = this.charBackground.x;
            _loc2_.y = 96;
            _loc2_.visible = true;
            _loc2_.part = EqpData.LINGQI_PARTS[_loc3_];
            this.lingQiDic[EqpData.LINGQI_PARTS[_loc3_]] = _loc2_;
            addChild(_loc2_);
            _loc3_++;
         }
      }
      
      private function createRenJuCell() : void
      {
         var _loc2_:RenJuCell = null;
         var _loc1_:int = int(EqpData.RENJU_PARTS.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new RenJuCell();
            _loc2_.visible = true;
            _loc2_.part = EqpData.RENJU_PARTS[_loc3_];
            this.renJuDic[EqpData.RENJU_PARTS[_loc3_]] = _loc2_;
            addChild(_loc2_);
            _loc3_++;
         }
         this.setRenJuCellXY();
      }
      
      public function clearSlotShenQi(param1:int) : void
      {
         this.shenqiDic[param1].visible = false;
         this.shenqiDic[param1].removeData();
         this.setShenQiCellXY(param1);
      }
      
      private function onClickPopupMenu(param1:MPopupMenuEvent) : void
      {
         var _loc2_:Object = this.currentCell.getCellValue();
         switch(param1.itemText)
         {
            case CN.XIE_XIA:
               this.unequip(_loc2_,this.currentCell.part);
               break;
            case CN.MENU_FADAOLIAOTIANKUANG:
               API.ui.content.chatPane.insertShowItem(_loc2_);
               break;
            case MENU_CHANGE_LINGQI_FACE:
               API.client.requestLingQiFaceList();
               break;
            case MENU_YATA_FIRE:
               API.client.requestRenJuResistance(1);
               break;
            case MENU_YATA_WATER:
               API.client.requestRenJuResistance(2);
               break;
            case MENU_YATA_THUNDER:
               API.client.requestRenJuResistance(3);
               break;
            case MENU_YATA_WIND:
               API.client.requestRenJuResistance(4);
         }
      }
      
      private function onRemoveHand(param1:Event) : void
      {
         API.customHander.removeTick(this.myImgChar);
      }
      
      private function clearPreviewChar() : void
      {
         if(this.myImgChar)
         {
            this.myImgChar.removeEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
            this.myImgChar.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
            API.customHander.removeTick(this.myImgChar);
            this.myImgChar = null;
         }
         BaseUtil.removeAllChild(this.mySprite);
      }
      
      private function preparePreviewChar() : void
      {
         if(this.myImgChar)
         {
            this.myImgChar.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand,false,0,true);
            this.myImgChar.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand,false,0,true);
         }
      }
      
      public function setSingleShenQiData(param1:Object) : void
      {
         this.shenqiDic[param1.position].visible = true;
         this.shenqiDic[param1.position]._isMyself = this._isMyself;
         this.shenqiDic[param1.position].setCellValue(param1);
         this.setShenQiCellXY(param1.position);
      }
      
      public function onDatReady() : void
      {
         var _loc1_:Array = ItemFactory.createInitEqpedItems(API.dataCenter.equippedItems);
         this.setData(_loc1_);
         var _loc2_:Array = ItemFactory.createInitShenQitems(API.dataCenter.shenQiItems);
         this.setShenqiData(_loc2_);
         var _loc3_:Array = ItemFactory.createInitHunjietems(API.dataCenter.hunjieItems);
         this.setHunjieData(_loc3_);
         var _loc4_:Array = ItemFactory.createInitLingQiItems(API.dataCenter.lingQiItems);
         this.setLingQiData(_loc4_);
         var _loc5_:Array = ItemFactory.createInitRenJuItems(API.dataCenter.renJuItems);
         this.setRenJuData(_loc5_);
      }
      
      public function clearLingQiEquipSlot(param1:int) : void
      {
         this.lingQiDic[param1].removeData();
         this.lingQiDic[param1].visible = true;
      }
      
      public function clearRenJuEquipSlot(param1:int) : void
      {
         this.renJuDic[param1].removeData();
         this.renJuDic[param1].visible = true;
      }
      
      private function setupMouseEvents() : void
      {
         var _loc1_:EquipmentWindowCell = null;
         var _loc2_:Object = null;
         addEventListener(MouseEvent.MOUSE_UP,this.onUp);
         for(_loc2_ in this.cellDic)
         {
            _loc1_ = this.cellDic[_loc2_];
            _loc1_.doubleClickEnabled = true;
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      public function setSingleLingQiData(param1:Object) : void
      {
         this.lingQiDic[param1.position].visible = true;
         this.lingQiDic[param1.position]._isMyself = this._isMyself;
         this.lingQiDic[param1.position].setCellValue(param1);
      }
      
      public function setSingleRenJuData(param1:Object) : void
      {
         this.renJuDic[param1.position].visible = true;
         this.renJuDic[param1.position]._isMyself = this._isMyself;
         this.renJuDic[param1.position].setCellValue(param1);
      }
      
      private function removeHunjieCellData() : void
      {
         var _loc1_:EquipmentWindowCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.hunjieDic)
         {
            _loc1_ = this.hunjieDic[_loc2_];
            _loc1_.removeData();
         }
      }
      
      private function onItemOut(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function removeLingQiMouseEvt() : void
      {
         var _loc1_:LingQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.lingQiDic)
         {
            _loc1_ = this.lingQiDic[_loc2_];
            _loc1_.doubleClickEnabled = false;
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      public function removeRenJuMouseEvt() : void
      {
         var _loc1_:RenJuCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.renJuDic)
         {
            _loc1_ = this.renJuDic[_loc2_];
            _loc1_.doubleClickEnabled = false;
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         API.customHander.addTick(this.myImgChar);
      }
      
      public function clearSlotLingQi(param1:int) : void
      {
         this.lingQiDic[param1].visible = true;
         this.lingQiDic[param1].removeData();
      }
      
      public function clearSlotRenJu(param1:int) : void
      {
         this.renJuDic[param1].visible = true;
         this.renJuDic[param1].removeData();
      }
      
      public function setLingQiData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         this.removeLingQiCellData();
         for each(_loc3_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
            if(this.lingQiDic[_loc2_])
            {
               this.lingQiDic[_loc2_].visible = true;
               this.lingQiDic[_loc2_]._isMyself = this._isMyself;
               this.lingQiDic[_loc2_].setCellValue(_loc3_);
            }
         }
      }
      
      public function setRenJuData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         this.removeRenJuCellData();
         for each(_loc3_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
            if(this.renJuDic[_loc2_])
            {
               this.renJuDic[_loc2_].visible = true;
               this.renJuDic[_loc2_]._isMyself = this._isMyself;
               this.renJuDic[_loc2_].setCellValue(_loc3_);
            }
         }
      }
      
      private function setShenQiCellXY(param1:int) : void
      {
         if(param1 == EquipmentPosition.JIAN)
         {
            if(this.shenqiDic[param1].visible)
            {
               this.shenqiDic[param1].x = this.charBackground.x;
               this.cell12.x = this.charBackground.x + 52;
               this.cell13.x = this.charBackground.x + 104;
            }
            else
            {
               this.cell12.x = this.charBackground.x + 32;
               this.cell13.x = this.charBackground.x + 74;
            }
         }
         else
         {
            this.shenqiDic[param1].x = this.charBackground.x;
            this.shenqiDic[param1].y = this.seriesEquipSameStageIcon.y - 42;
         }
      }
      
      private function setRenJuCellXY() : void
      {
         var _loc3_:LingQiCell = null;
         var _loc1_:RenJuCell = null;
         var _loc2_:Object = null;
         _loc3_ = this.lingQiDic[EqpData.LINGQI_PARTS[0]];
         for(_loc2_ in this.renJuDic)
         {
            _loc1_ = this.renJuDic[_loc2_];
            if(_loc3_)
            {
               _loc1_.x = _loc3_.x;
               _loc1_.y = _loc3_.y - _loc1_.height - 2;
            }
            else
            {
               _loc1_.x = this.charBackground.x;
               _loc1_.y = this.cell0.y;
            }
         }
      }
      
      private function removeSeriesEquipTooltip() : void
      {
         var _loc1_:* = undefined;
         for each(_loc1_ in this.seriesEquipTooltips)
         {
            _loc1_.removeTip();
            _loc1_ = null;
         }
      }
      
      private function createHunjieCell() : void
      {
         var _loc2_:EquipmentWindowCell = null;
         var _loc1_:int = 1;
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new EquipCellF();
            _loc2_.y = this.cell12.y;
            _loc2_.visible = true;
            _loc2_.part = EqpData.HUNJIE_PARTS[_loc3_];
            this.hunjieDic[EqpData.HUNJIE_PARTS[_loc3_]] = _loc2_;
            _loc2_.equipNameText.text = LangUtil.get("EQUIPMENT_EQUIP_HJ");
            addChild(_loc2_);
            this.setHunjieXY(EqpData.HUNJIE_PARTS[_loc3_]);
            _loc3_++;
         }
      }
      
      public function set isMyself(param1:Boolean) : void
      {
         this._isMyself = param1;
         if(!param1)
         {
            this.removeMouseEvents();
            this.removeShenQiMouseEvt();
            this.removeLingQiMouseEvt();
            this.removeRenJuMouseEvt();
         }
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         if(this.dragModel.dragData == null && Boolean(param1.target.getCellValue()))
         {
            this.dragModel.createDragDataProxy(stage,param1.target.getCellIcon(),param1.target.getCellValue(),DragManager.EQUIP_WINDOW);
         }
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      public function setHuiZhangData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         this.removeHuiZhangCellData();
         for each(_loc3_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
            if(this.huiZhangDic[_loc2_])
            {
               this.huizhangCell.visible = true;
               this.hunjieDic[_loc2_]._isMyself = this._isMyself;
               this.hunjieDic[_loc2_].setCellValue(_loc3_);
            }
         }
      }
      
      private function removeLingQiCellData() : void
      {
         var _loc1_:LingQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.lingQiDic)
         {
            _loc1_ = this.lingQiDic[_loc2_];
            _loc1_.visible = true;
            _loc1_.removeData();
         }
      }
      
      private function removeRenJuCellData() : void
      {
         var _loc1_:RenJuCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.renJuDic)
         {
            _loc1_ = this.renJuDic[_loc2_];
            _loc1_.visible = true;
            _loc1_.removeData();
         }
      }
      
      public function setSingleHunjieData(param1:Object) : void
      {
         this.hunjieDic[param1.position].visible = true;
         this.hunjieDic[param1.position]._isMyself = this._isMyself;
         this.hunjieDic[param1.position].setCellValue(param1);
         this.setHunjieXY();
      }
      
      private function setHunjieXY(param1:int = 0) : void
      {
         var _loc2_:EquipmentWindowCell = null;
         for each(_loc2_ in this.hunjieDic)
         {
            if(_loc2_.icon)
            {
               _loc2_.x = this.charBackground.x + 146 - _loc2_.width;
            }
            else
            {
               _loc2_.x = this.charBackground.x + 144 - _loc2_.width;
            }
            _loc2_.y = this.seriesEquipSameStageIcon.y - 42 - param1 * _loc2_.height - param1 * 1;
            param1++;
         }
      }
      
      public function setHunjieData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         this.removeHunjieCellData();
         for each(_loc3_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
            if(this.hunjieDic[_loc2_])
            {
               this.hunjieDic[_loc2_].visible = true;
               this.hunjieDic[_loc2_]._isMyself = this._isMyself;
               this.hunjieDic[_loc2_].setCellValue(_loc3_);
            }
         }
         this.setHunjieXY();
      }
      
      private function setSeriesIcon(param1:Array = null) : void
      {
         var _loc2_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc9_:Boolean = false;
         var _loc10_:Boolean = false;
         var _loc11_:Array = null;
         var _loc12_:Array = null;
         var _loc13_:int = 0;
         var _loc14_:Object = null;
         var _loc15_:String = null;
         var _loc16_:String = null;
         var _loc17_:String = null;
         this.removeSeriesEquipTooltip();
         var _loc3_:Array = [];
         if(this._isMyself)
         {
            _loc2_ = ItemFactory.createInitEqpedItems(API.dataCenter.equippedItems);
         }
         else
         {
            _loc2_ = param1;
         }
         if(_loc2_.length > 11)
         {
            for each(_loc14_ in _loc2_)
            {
               if(ItemType.isItemAPlayerZhuangBei(_loc14_.id) && !ItemType.isItemAShiZhuang(_loc14_.id) && !ItemFactory.isItemAYuLian(_loc14_.id) && !ItemFactory.isItemAHuiZhang(_loc14_.id))
               {
                  _loc3_.push(_loc14_);
               }
            }
         }
         this.purpleCount = ItemFactory.getPurpleCount(_loc2_);
         this.fullStarCount = ItemFactory.getFullStarCount(_loc2_);
         this.fullStoneCount = ItemFactory.getFullStoneCount(_loc2_);
         if(this.purpleCount > 0)
         {
            this.strengthIcon1.setData(this.purpleCount);
         }
         if(this.fullStarCount > 0)
         {
            this.strengthIcon2.setData(this.fullStarCount);
         }
         if(this.fullStoneCount > 0)
         {
            this.strengthIcon3.setData(this.fullStoneCount);
         }
         this.strengthIcon1.visible = this.purpleCount > 0 ? true : false;
         this.strengthIcon2.visible = this.fullStarCount > 0 ? true : false;
         this.strengthIcon3.visible = this.fullStoneCount > 0 ? true : false;
         this.seriesEquipEffects = [];
         this.seriesEquipEffectsNext = [];
         for each(_loc5_ in ItemFactory.SERIES_EQUIP_DAT_NAMES)
         {
            this.seriesEquipEffects.push(ItemFactory.getEffectText(_loc5_,this.getEqpCount(_loc5_),_loc2_));
         }
         for each(_loc6_ in ItemFactory.SERIES_EQUIP_DAT_NAMES)
         {
            this.seriesEquipEffectsNext.push(ItemFactory.getNextEffectText(_loc6_,this.getEqpCount(_loc6_),_loc2_));
         }
         _loc7_ = ItemFactory.isSameStage(_loc3_);
         _loc8_ = ItemFactory.isAllPurple(_loc3_);
         _loc9_ = ItemFactory.isFullStar(_loc3_);
         _loc10_ = ItemFactory.isFullStone(_loc3_);
         _loc11_ = [_loc7_,_loc8_,_loc9_,_loc10_];
         _loc12_ = [this.sameStageCount,this.purpleCount,this.fullStarCount,this.fullStoneCount];
         _loc13_ = 0;
         while(_loc13_ < 4)
         {
            this.seriesEquipIcons[_loc13_].filters = _loc11_[_loc13_] ? null : Style.getDisableFilter();
            if(_loc13_ == 0)
            {
               _loc16_ = _loc11_[_loc13_] ? CN.EQUIPMENT_SERIES_TIP_ACTIVE : CN.EQUIPMENT_SERIES_TIP_UNACTIVE;
               _loc15_ = CN.replaceString(CN.EQUIPMENT_SERIES_TIP,CN.EQUIPMENT_SERIES_DATA[_loc13_].name,_loc16_,CN.EQUIPMENT_SERIES_DATA[_loc13_].desc,this.seriesEquipEffects[_loc13_]);
            }
            else
            {
               _loc16_ = _loc11_[_loc13_] ? LangUtil.get("EQUIP_PANE_YIJIHUO") : CN.replaceString(LangUtil.get("EQUIP_PANE_JIHUO_ZHONG_RED"),_loc12_[_loc13_]);
               if(_loc12_[_loc13_] == 12)
               {
                  _loc15_ = CN.replaceString(CN.EQUIPMENT_SERIES_TIP,CN.EQUIPMENT_SERIES_DATA[_loc13_].name,_loc16_,CN.EQUIPMENT_SERIES_DATA[_loc13_].desc,this.seriesEquipEffects[_loc13_]);
               }
               else
               {
                  _loc17_ = CN.replaceString(LangUtil.get("EQUIP_PANE_JIHUO_ZHONG_GRAY"),_loc12_[_loc13_] + 1);
                  _loc15_ = CN.replaceString(LangUtil.get("EQUIPMENT_SERIES_TIP2"),CN.EQUIPMENT_SERIES_DATA[_loc13_].name,_loc16_,CN.EQUIPMENT_SERIES_DATA[_loc13_].desc,this.seriesEquipEffects[_loc13_],_loc17_,this.seriesEquipEffectsNext[_loc13_]);
               }
            }
            this.seriesEquipTooltips.push(MToolTipText.createToolTip(PopUpMananger.stage,this.seriesEquipIcons[_loc13_],_loc15_));
            _loc13_++;
         }
      }
      
      private function getEqpCount(param1:String) : int
      {
         switch(param1)
         {
            case ItemFactory.SERIES_EQUIP_DAT_NAMES[0]:
               return this.sameStageCount;
            case ItemFactory.SERIES_EQUIP_DAT_NAMES[1]:
               return this.purpleCount;
            case ItemFactory.SERIES_EQUIP_DAT_NAMES[2]:
               return this.fullStarCount;
            case ItemFactory.SERIES_EQUIP_DAT_NAMES[3]:
               return this.fullStoneCount;
            default:
               return 0;
         }
      }
      
      private function onItemUp(param1:MSpriteEvent) : void
      {
         var _loc2_:ItemEvent = null;
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(this.dragModel.dragData != null && this.dragModel.dragSource == DragManager.ITEM_WINDOW)
         {
            if(UIConfig.isEnableMove)
            {
               UIConfig.isEnableMove = false;
               Mouse.show();
            }
            if(param1.target.getCellValue() != null && param1.target.getCellValue().category == this.dragModel.dragData.category && param1.target.getCellValue().id == this.dragModel.dragData.id)
            {
               this.dragModel.removeDragDataProxy();
               return;
            }
            if(EquipmentPosition.getItemEquipPosition(this.dragModel.dragData.id) == param1.target.part)
            {
               _loc2_ = new ItemEvent(ItemEvent.USE);
               _loc2_.data = this.dragModel.dragData;
               dispatchEvent(_loc2_);
            }
            this.dragModel.removeDragDataProxy();
         }
         else
         {
            this.dragModel.removeDragDataProxy();
         }
      }
      
      private function setLingQiMouseEvt() : void
      {
         var _loc1_:LingQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.lingQiDic)
         {
            _loc1_ = this.lingQiDic[_loc2_];
            _loc1_.doubleClickEnabled = true;
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      private function setShenQiMouseEvt() : void
      {
         var _loc1_:ShenQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.shenqiDic)
         {
            _loc1_ = this.shenqiDic[_loc2_];
            _loc1_.doubleClickEnabled = true;
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      private function removeShenQiMouseEvt() : void
      {
         var _loc1_:ShenQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.shenqiDic)
         {
            _loc1_ = this.shenqiDic[_loc2_];
            _loc1_.doubleClickEnabled = false;
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      private function setRenJuMouseEvt() : void
      {
         var _loc1_:RenJuCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.renJuDic)
         {
            _loc1_ = this.renJuDic[_loc2_];
            _loc1_.doubleClickEnabled = true;
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
      
      private function removeCellData() : void
      {
         var _loc1_:EquipmentWindowCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.cellDic)
         {
            _loc1_ = this.cellDic[_loc2_];
            _loc1_.removeData();
         }
      }
      
      public function getCell(param1:int) : EquipmentWindowCell
      {
         return this.cellDic[param1];
      }
      
      private function onUp(param1:MouseEvent) : void
      {
         var _loc2_:ItemEvent = null;
         if(this.dragModel.dragData != null && !(param1.target is EquipmentWindowCell))
         {
            if(this.dragModel.dragSource == DragManager.ITEM_WINDOW)
            {
               if(UIConfig.isEnableMove)
               {
                  UIConfig.isEnableMove = false;
                  Mouse.show();
               }
               _loc2_ = new ItemEvent(ItemEvent.USE);
               _loc2_.data = this.dragModel.dragData;
               dispatchEvent(_loc2_);
            }
            this.dragModel.removeDragDataProxy();
         }
      }
      
      public function get itemWindow() : *
      {
         return API.ui.content.itemFrame;
      }
      
      public function clearSlot(param1:int) : void
      {
         this.cellDic[param1].removeData();
         this.setSeriesIcon();
      }
      
      private function createHuiZhangCell() : void
      {
         this.huizhangCell = new EquipCellF();
         this.huizhangCell.y = 96;
         this.huizhangCell.x = this.charBackground.x + 144 - this.huizhangCell.width;
         this.huizhangCell.visible = true;
         addChild(this.huizhangCell);
      }
      
      public function removeMouseEvents() : void
      {
         var _loc1_:EquipmentWindowCell = null;
         var _loc2_:Object = null;
         removeEventListener(MouseEvent.MOUSE_UP,this.onUp);
         for(_loc2_ in this.cellDic)
         {
            _loc1_ = this.cellDic[_loc2_];
            _loc1_.doubleClickEnabled = false;
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut);
            _loc1_.removeEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick);
         }
      }
   }
}

