package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.EquipStrengthIconCount;
   import com.mxw.uifl.controls.cell.ShenQiCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.lingQi.LingQiCell;
   import com.mxw.uifl.controls.renJu.RenJuCell;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.utils.Dictionary;
   
   public class RankEquipPane2 extends Sprite
   {
      
      private static const CHAR_WIDTH:Number = 146;
      
      private static const CHAR_HEIGHT:Number = 208;
      
      public var quanZiIcon:Sprite;
      
      private var _data:Object;
      
      private var fullStarCount:int;
      
      private var charOnlineTip:MLabel;
      
      private var loader:UISwfMovieClipAgent;
      
      private var strengthIcon1:EquipStrengthIconCount;
      
      private var strengthIcon2:EquipStrengthIconCount;
      
      private var fullStoneCount:int;
      
      private var charBackground:Sprite;
      
      private var strengthIcon3:EquipStrengthIconCount;
      
      private var seriesEquipIcons:Array;
      
      private var purpleCount:int;
      
      private var charBg:Sprite;
      
      private var cellDic:Dictionary;
      
      private var sameStageCount:int = 1;
      
      private var _isMyself:Boolean;
      
      public var dengJieIcon:Sprite;
      
      public var manRongIcon:Sprite;
      
      private var shenqiDic:Dictionary;
      
      private var seriesEquipEffects:Array;
      
      private var hunjieDic:Dictionary;
      
      private var seriesEquipEffectsNext:Array;
      
      private var rankManager:RankWindowManager = RankWindowManager.getInstance();
      
      private var seriesEquipTooltips:Array;
      
      private var myImgChar:CharacterSprite;
      
      private var lingQiDic:Dictionary;
      
      private var renJuDic:Dictionary;
      
      private var icon:Sprite;
      
      public var manXingIcon:Sprite;
      
      public function RankEquipPane2()
      {
         super();
         this.initUI();
      }
      
      public function setCharEquipData(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         if(!param1)
         {
            return;
         }
         this.removeCharData();
         this._data = param1;
         if(param1.id == -1)
         {
            this.charOnlineTip.visible = true;
         }
         else
         {
            this._isMyself = param1.id == API.dataCenter.stats.id;
            this.charOnlineTip.visible = false;
            this.setImgChar(param1.face);
            for each(_loc3_ in param1.equipItems)
            {
               _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
               if(this.cellDic[_loc2_])
               {
                  this.cellDic[_loc2_].setCellData(_loc3_,this._isMyself);
               }
            }
         }
         this.setSeriesIcon();
      }
      
      private function createHunjieCell() : void
      {
         var _loc2_:RankEquipPaneCell2 = null;
         var _loc3_:int = 0;
         var _loc1_:int = 1;
         _loc3_ = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new RankEquipPaneCell2();
            _loc2_.x = 147;
            _loc2_.y = 138;
            _loc2_.part = EqpData.HUNJIE_PARTS[_loc3_];
            _loc2_.equipNameText.text = LangUtil.get("EQUIPMENT_EQUIP_HJ");
            _loc2_.visible = true;
            addChild(_loc2_);
            this.hunjieDic[EqpData.HUNJIE_PARTS[_loc3_]] = _loc2_;
            _loc3_++;
         }
      }
      
      public function set3V3Title(param1:int) : void
      {
         this.removeTitle();
         this.icon = PicTool.getPaiHang3V3Icon(param1);
         this.icon.x = 117;
         this.icon.y = 30;
         addChild(this.icon);
      }
      
      private function createShenQiCell() : void
      {
         var _loc2_:ShenQiCell = null;
         var _loc1_:int = 2;
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new ShenQiCell();
            _loc2_.part = EqpData.SHENQI_PARTS[_loc3_];
            _loc2_.visible = false;
            addChild(_loc2_);
            this.shenqiDic[EqpData.SHENQI_PARTS[_loc3_]] = _loc2_;
            this.setShenQiCellXY(EqpData.SHENQI_PARTS[_loc3_]);
            _loc3_++;
         }
      }
      
      private function createIcon() : void
      {
         var _loc1_:int = 63;
         var _loc2_:int = 180;
         this.dengJieIcon = new UISwfMovieClipAgent("UISwf_RankWindow_DengJieIcon",true).mcIgnoreLoading;
         this.dengJieIcon.x = _loc1_;
         this.dengJieIcon.y = _loc2_;
         addChild(this.dengJieIcon);
         _loc1_ += this.dengJieIcon.width + 10;
         this.quanZiIcon = new UISwfMovieClipAgent("UISwf_RankWindow_QuanZiIcon",true).mcIgnoreLoading;
         this.quanZiIcon.x = _loc1_;
         this.quanZiIcon.y = _loc2_;
         addChild(this.quanZiIcon);
         _loc1_ += this.quanZiIcon.width + 10;
         this.manXingIcon = new UISwfMovieClipAgent("UISwf_RankWindow_ManXingIcon",true).mcIgnoreLoading;
         this.manXingIcon.x = _loc1_;
         this.manXingIcon.y = _loc2_;
         addChild(this.manXingIcon);
         _loc1_ += this.manXingIcon.width + 10;
         this.manRongIcon = new UISwfMovieClipAgent("UISwf_RankWindow_ManRongIcon",true).mcIgnoreLoading;
         this.manRongIcon.x = _loc1_;
         this.manRongIcon.y = _loc2_;
         addChild(this.manRongIcon);
         this.dengJieIcon.filters = this.quanZiIcon.filters = this.manXingIcon.filters = this.manRongIcon.filters = Style.getDisableFilter();
      }
      
      private function createEquipCell() : void
      {
         var _loc2_:RankEquipPaneCell2 = null;
         var _loc1_:int = 14;
         var _loc3_:uint = 75;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:int = 0;
         while(_loc6_ <= _loc1_)
         {
            _loc2_ = new RankEquipPaneCell2();
            _loc2_.part = EqpData.EQUIP_PARTS[_loc6_];
            _loc2_.equipNameText.text = EqpData.EQUIP_NAMES[_loc6_];
            this.cellDic[EqpData.EQUIP_PARTS[_loc6_]] = _loc2_;
            if(_loc6_ >= 14)
            {
               _loc2_.x = 147;
               _loc2_.y = 138 - _loc2_.height - 2;
            }
            else if(_loc6_ > 11)
            {
               _loc2_.x = _loc3_;
               _loc2_.y = this.charBg.y + this.charBg.height + 2;
               _loc3_ += _loc2_.width + 2;
            }
            else if(_loc6_ > 5)
            {
               _loc2_.x = this.charBg.x + this.charBg.width + 4;
               _loc2_.y = _loc5_;
               _loc5_ += _loc2_.height + 2;
            }
            else
            {
               _loc2_.x = 0;
               _loc2_.y = _loc4_;
               _loc4_ += _loc2_.height + 2;
            }
            addChild(_loc2_);
            _loc6_++;
         }
      }
      
      public function setTitle(param1:int) : void
      {
         this.removeTitle();
         this.icon = PicTool.getPaiHangIcon(param1);
         this.icon.x = 117;
         this.icon.y = 30;
         addChild(this.icon);
      }
      
      public function removeLingQiCellData() : void
      {
         var _loc1_:LingQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.lingQiDic)
         {
            _loc1_ = this.lingQiDic[_loc2_];
            _loc1_.visible = false;
            _loc1_.removeData();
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
               ShenQiCell(this.shenqiDic[_loc2_]).visible = true;
               this.shenqiDic[_loc2_].setCellValue(_loc3_);
               this.setShenQiCellXY(_loc2_);
            }
         }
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
               LingQiCell(this.lingQiDic[_loc2_]).visible = true;
               this.lingQiDic[_loc2_]._isMyself = false;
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
               RenJuCell(this.renJuDic[_loc2_]).visible = true;
               this.renJuDic[_loc2_]._isMyself = false;
               this.renJuDic[_loc2_].setCellValue(_loc3_);
            }
         }
      }
      
      public function setHunjieData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc4_:Object = null;
         this.removeHunjieCellData();
         var _loc3_:int = 0;
         for each(_loc4_ in param1)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(_loc4_.id);
            if(this.hunjieDic[_loc2_])
            {
               RankEquipPaneCell2(this.hunjieDic[_loc2_]).visible = true;
               this.hunjieDic[_loc2_].setCellData(_loc4_,this._isMyself);
            }
            _loc3_++;
         }
      }
      
      public function removeTitle() : void
      {
         if(this.icon)
         {
            removeChild(this.icon);
            this.icon = null;
         }
      }
      
      public function onCharSimpleInfo(param1:CharacterSimpleInfo) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:Array = null;
         if(Boolean(this.rankManager.currClickCellInfo) && param1.cid == this.rankManager.currClickCellInfo.charId)
         {
            _loc2_ = ItemFactory.createInitEqpedItems(param1.equippedItems);
            _loc3_ = ItemFactory.createInitShenQitems(param1.shenqiItems);
            _loc4_ = ItemFactory.createInitHunjietems(param1.ringItems);
            _loc5_ = ItemFactory.createInitLingQiItems(param1.lingQiItems);
            _loc7_ = ItemFactory.createInitRenJuItems(param1.renJuItems);
            UIConfig.rankEquipData = _loc2_;
            _loc6_ = {};
            _loc6_.id = param1.cid;
            _loc6_.face = param1.face;
            _loc6_.praiseCount = param1.chongBai;
            _loc6_.biShiCount = param1.biShi;
            _loc6_.equipItems = _loc2_;
            _loc6_.petId = param1.petId;
            this.setCharEquipData(_loc6_);
            this.setShenqiData(_loc3_);
            this.setHunjieData(_loc4_);
            this.setLingQiData(_loc5_);
            this.setRenJuData(_loc7_);
         }
      }
      
      private function onComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
         }
         this.charBg = this.loader.mcIgnoreLoading;
         this.charBg.x = 43;
         addChild(this.charBg);
         this.charBackground = new UISwfMovieClipAgent("UISwf_Char_EquipFront_background",true).mcIgnoreLoading;
         this.charBg.addChild(this.charBackground);
         this.charBg.mouseChildren = this.charBg.mouseEnabled = false;
         this.shenqiDic = new Dictionary();
         this.hunjieDic = new Dictionary();
         this.cellDic = new Dictionary();
         this.lingQiDic = new Dictionary();
         this.renJuDic = new Dictionary();
         this.createEquipCell();
         this.createShenQiCell();
         this.createHunjieCell();
         this.createLingQiCell();
         this.createRenJuCell();
         this.charOnlineTip = BaseUtil.getLabel2(CN.ON_LINE_PLAYER,this.charBg.width,UIConfig.UI_YELLOW);
         this.charOnlineTip.x = 80;
         this.charOnlineTip.y = 100;
         this.charOnlineTip.text = CN.ON_LINE_PLAYER;
         addChild(this.charOnlineTip);
         this.createIcon();
         this.seriesEquipTooltips = [];
         this.seriesEquipIcons = [this.dengJieIcon,this.quanZiIcon,this.manXingIcon,this.manRongIcon];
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
      }
      
      public function removeCharData() : void
      {
         var _loc1_:RankEquipPaneCell2 = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.cellDic)
         {
            _loc1_ = this.cellDic[_loc2_];
            _loc1_.removeData();
         }
         if(this.myImgChar)
         {
            if(this.charBg.contains(this.myImgChar))
            {
               this.charBg.removeChild(this.myImgChar);
            }
         }
         this.removeHunjieCellData();
         this.removeShenqiCellData();
         this.removeLingQiCellData();
         this.removeRenJuCellData();
         this.removeSeriesEquipTooltip();
         var _loc3_:int = 0;
         while(_loc3_ < 4)
         {
            this.seriesEquipIcons[_loc3_].filters = Style.getDisableFilter();
            _loc3_++;
         }
         this._data = null;
         this.charOnlineTip.visible = true;
      }
      
      private function initUI() : void
      {
         this.loader = new UISwfMovieClipAgent("UISwf_RankWindow_CharBg",true);
         if(this.loader.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this.charBg);
            this.loader.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
      }
      
      private function setSeriesIcon() : void
      {
         var _loc1_:Array = null;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         var _loc8_:Array = null;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:Object = null;
         var _loc12_:String = null;
         var _loc13_:String = null;
         var _loc14_:String = null;
         this.removeSeriesEquipTooltip();
         if(this._data)
         {
            _loc1_ = [];
            if(this._data.equipItems.length > 11)
            {
               for each(_loc11_ in this._data.equipItems)
               {
                  if(ItemType.isItemAPlayerZhuangBei(_loc11_.id) && !ItemType.isItemAShiZhuang(_loc11_.id) && !ItemFactory.isItemAYuLian(_loc11_.id) && !ItemFactory.isItemAHuiZhang(_loc11_.id))
                  {
                     _loc1_.push(_loc11_);
                  }
               }
            }
            this.purpleCount = ItemFactory.getPurpleCount(this._data.equipItems);
            this.fullStarCount = ItemFactory.getFullStarCount(this._data.equipItems);
            this.fullStoneCount = ItemFactory.getFullStoneCount(this._data.equipItems);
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
            for each(_loc2_ in ItemFactory.SERIES_EQUIP_DAT_NAMES)
            {
               this.seriesEquipEffects.push(ItemFactory.getEffectText(_loc2_,this.getEqpCount(_loc2_),this._data.equipItems));
            }
            for each(_loc3_ in ItemFactory.SERIES_EQUIP_DAT_NAMES)
            {
               this.seriesEquipEffectsNext.push(ItemFactory.getNextEffectText(_loc3_,this.getEqpCount(_loc3_),this._data.equipItems));
            }
            _loc4_ = ItemFactory.isSameStage(_loc1_);
            _loc5_ = ItemFactory.isAllPurple(_loc1_);
            _loc6_ = ItemFactory.isFullStar(_loc1_);
            _loc7_ = ItemFactory.isFullStone(_loc1_);
            _loc8_ = [_loc4_,_loc5_,_loc6_,_loc7_];
            _loc9_ = [this.sameStageCount,this.purpleCount,this.fullStarCount,this.fullStoneCount];
            _loc10_ = 0;
            while(_loc10_ < 4)
            {
               this.seriesEquipIcons[_loc10_].filters = _loc8_[_loc10_] ? null : Style.getDisableFilter();
               if(_loc10_ == 0)
               {
                  _loc13_ = _loc8_[_loc10_] ? CN.EQUIPMENT_SERIES_TIP_ACTIVE : CN.EQUIPMENT_SERIES_TIP_UNACTIVE;
                  _loc12_ = CN.replaceString(CN.EQUIPMENT_SERIES_TIP,CN.EQUIPMENT_SERIES_DATA[_loc10_].name,_loc13_,CN.EQUIPMENT_SERIES_DATA[_loc10_].desc,this.seriesEquipEffects[_loc10_]);
               }
               else
               {
                  _loc13_ = _loc8_[_loc10_] ? LangUtil.get("EQUIP_PANE_YIJIHUO") : CN.replaceString(LangUtil.get("EQUIP_PANE_JIHUO_ZHONG_RED"),_loc9_[_loc10_]);
                  if(_loc9_[_loc10_] == 12)
                  {
                     _loc12_ = CN.replaceString(CN.EQUIPMENT_SERIES_TIP,CN.EQUIPMENT_SERIES_DATA[_loc10_].name,_loc13_,CN.EQUIPMENT_SERIES_DATA[_loc10_].desc,this.seriesEquipEffects[_loc10_]);
                  }
                  else
                  {
                     _loc14_ = CN.replaceString(LangUtil.get("EQUIP_PANE_JIHUO_ZHONG_GRAY"),_loc9_[_loc10_] + 1);
                     _loc12_ = CN.replaceString(LangUtil.get("EQUIPMENT_SERIES_TIP2"),CN.EQUIPMENT_SERIES_DATA[_loc10_].name,_loc13_,CN.EQUIPMENT_SERIES_DATA[_loc10_].desc,this.seriesEquipEffects[_loc10_],_loc14_,this.seriesEquipEffectsNext[_loc10_]);
                  }
               }
               this.seriesEquipTooltips.push(MToolTipText.createToolTip(API.stage,this.seriesEquipIcons[_loc10_],_loc12_));
               _loc10_++;
            }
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
            _loc2_.x = 45;
            _loc2_.y = 138 - _loc2_.height - 2;
            _loc2_.visible = false;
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
      
      public function removeShenqiCellData() : void
      {
         var _loc1_:ShenQiCell = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.shenqiDic)
         {
            _loc1_ = this.shenqiDic[_loc2_];
            _loc1_.visible = false;
            _loc1_.removeData();
            this.setShenQiCellXY(int(_loc2_));
         }
      }
      
      public function removeRenJuCellData() : void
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
      
      public function removeHunjieCellData() : void
      {
         var _loc1_:RankEquipPaneCell2 = null;
         var _loc2_:Object = null;
         for(_loc2_ in this.hunjieDic)
         {
            _loc1_ = this.hunjieDic[_loc2_];
            _loc1_.visible = true;
            _loc1_.removeData();
         }
      }
      
      private function onRemoveHand(param1:Event) : void
      {
         API.customHander.removeTick(this.myImgChar);
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         API.customHander.addTick(this.myImgChar);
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
      
      private function setImgChar(param1:int) : void
      {
         this.myImgChar = API.characterHandler.getCharAliveLookJustFace(param1) as CharacterSprite;
         this.myImgChar.x = CHAR_WIDTH >> 1;
         this.myImgChar.y = CHAR_HEIGHT - 35;
         this.myImgChar.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         this.myImgChar.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
         this.charBg.addChild(this.myImgChar);
      }
      
      private function setShenQiCellXY(param1:int) : void
      {
         if(param1 == EquipmentPosition.JIAN)
         {
            if(this.shenqiDic[param1].visible)
            {
               this.shenqiDic[param1].x = 45;
               this.shenqiDic[param1].y = 210;
               this.cellDic[EqpData.EQUIP_PARTS[12]].x = 95;
               this.cellDic[EqpData.EQUIP_PARTS[13]].x = 147;
            }
            else
            {
               this.cellDic[EqpData.EQUIP_PARTS[12]].x = 75;
               this.cellDic[EqpData.EQUIP_PARTS[13]].x = 117;
            }
         }
         else
         {
            this.shenqiDic[param1].x = 45;
            this.shenqiDic[param1].y = 138;
         }
      }
      
      private function setRenJuCellXY() : void
      {
         var _loc3_:LingQiCell = null;
         var _loc1_:RenJuCell = null;
         var _loc2_:Object = null;
         _loc3_ = LingQiCell(this.lingQiDic[EqpData.LINGQI_PARTS[0]]);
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
               _loc1_.x = this.charBg.x + 2;
               _loc1_.y = 0;
            }
         }
      }
   }
}

