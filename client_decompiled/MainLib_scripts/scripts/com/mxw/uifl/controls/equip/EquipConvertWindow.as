package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipConvertWindow extends UIWindow
   {
      
      private static const COST_ITEM_ID:int = 16000183;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _itemDropBox:ItemDropBox;
      
      private var _materialBox:ItemCaiLiaoBox;
      
      private var _materialCostLabel:TextArea2;
      
      private var _resultBox:Sprite;
      
      private var _resultTextField:TextArea2;
      
      private var _startBtn:MButton3;
      
      private var _cancelBtn:MButton3;
      
      private var _itemData:EqpData;
      
      private var _convertedItemId:int = 0;
      
      public function EquipConvertWindow()
      {
         super(360,407,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         UIConfig.isEnableDrag = true;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         if(this._itemDropBox && this._itemDropBox.dropBtn)
         {
            this._itemDropBox.dropBtn.removeEventListener(MouseEvent.CLICK,this.clickDropBtnHandler);
         }
         if(this._startBtn)
         {
            this._startBtn.removeEventListener(MouseEvent.CLICK,this.startHandler);
         }
         if(this._cancelBtn)
         {
            this._cancelBtn.removeEventListener(MouseEvent.CLICK,this.cancelHandler);
         }
         super.onCloseBtnClick(param1);
         if(API.ui.content.itemFrame && API.ui.content.contains(API.ui.content.itemFrame))
         {
            API.ui.content.setDOShow2(API.ui.content.itemFrame,false);
         }
      }
      
      override protected function createChildren() : void
      {
         title = "职业装备转换";
         dats = [];
         this.initUI();
      }
      
      override protected function onDatReady() : void
      {
         this.updateView();
      }
      
      public function showView() : void
      {
         this.backItemToEquip();
         this.updateView();
      }
      
      public function backItemToEquip() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemData = null;
         this._convertedItemId = 0;
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         this._itemDropBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this.updateView();
      }
      
      private function initUI() : void
      {
         var _loc5_:Number = Number(NaN);
         var _loc1_:Sprite = new MPane_background();
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = 80;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setPosition(_loc1_.x + 6,_loc1_.y + 6);
         this._descTextField.setSize(_loc1_.width - 12,_loc1_.height - 12);
         addChild(this._descTextField);
         this._descTextField.line.visible = false;
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.x = UIConfig.CONTENT_GAP;
         this._itemDropBox.y = 120;
         this._itemDropBox.setSize(83,241);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         addChild(this._itemDropBox);
         var _loc2_:MGlowLabel = new MGlowLabel();
         _loc2_.color = UIConfig.UI_ORANGE;
         _loc2_.text = "转换材料";
         _loc2_.adjustContent = false;
         _loc5_ = this._itemDropBox.x + this._itemDropBox.width + 4;
         _loc2_.setSize(258,20);
         _loc2_.align = "center";
         _loc2_.setPosition(_loc5_,this._itemDropBox.y);
         addChild(_loc2_);
         this._materialBox = new ItemCaiLiaoBox(false);
         this._materialBox.setSize(60,88);
         this._materialBox.x = _loc5_ + (258 - this._materialBox.width) / 2;
         this._materialBox.y = _loc2_.y + 24;
         this._materialBox.label.text = "";
         addChild(this._materialBox);
         this._materialCostLabel = new TextArea2();
         this._materialCostLabel.setSize(258,36);
         this._materialCostLabel.setPosition(_loc5_,this._materialBox.y + 64);
         this._materialCostLabel.hasGlow = true;
         this._materialCostLabel.type = TextFieldType.DYNAMIC;
         this._materialCostLabel.textField.selectable = false;
         this._materialCostLabel.textField.multiline = true;
         this._materialCostLabel.textField.wordWrap = true;
         var _loc6_:TextFormat = this._materialCostLabel.textFormat;
         _loc6_.align = "center";
         _loc6_.leading = 2;
         this._materialCostLabel.textFormat = _loc6_;
         addChild(this._materialCostLabel);
         this._resultBox = new Sprite();
         this._resultBox.x = _loc5_;
         this._resultBox.y = this._materialBox.y + 102;
         var _loc3_:Sprite = new MPane_background();
         _loc3_.width = 258;
         _loc3_.height = 120;
         this._resultBox.addChild(_loc3_);
         addChild(this._resultBox);
         this._resultTextField = new TextArea2();
         this._resultTextField.setSize(246,108);
         this._resultTextField.setPosition(6,6);
         var _loc4_:TextFormat = this._resultTextField.textFormat;
         _loc4_.color = 16777215;
         _loc4_.leading = 4;
         this._resultTextField.textFormat = _loc4_;
         this._resultTextField.hasGlow = true;
         this._resultTextField.type = TextFieldType.DYNAMIC;
         this._resultTextField.textField.selectable = false;
         this._resultBox.addChild(this._resultTextField);
         this._startBtn = new MButtonF();
         this._startBtn.width = UIConfig.btn_width_three;
         this._startBtn.text = "转换";
         this._startBtn.x = 68;
         this._startBtn.y = 407 - this._startBtn.height - 5;
         this._startBtn.addEventListener(MouseEvent.CLICK,this.startHandler,false,0,true);
         addChild(this._startBtn);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.width = UIConfig.btn_width_two;
         this._cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         this._cancelBtn.x = 360 - 68 - this._cancelBtn.width;
         this._cancelBtn.y = 407 - this._cancelBtn.height - 5;
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.cancelHandler,false,0,true);
         addChild(this._cancelBtn);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      private function clickDropBtnHandler(param1:Event) : void
      {
         if(this._itemDropBox.dropBtn.text == CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1])
         {
            this.backItemToEquip();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("UpShelfCursor");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.validateItem;
         }
      }
      
      private function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      private function validateItem(param1:ItemData) : Boolean
      {
         var _loc2_:EqpData = null;
         if(!param1)
         {
            return false;
         }
         if(!ItemType.isItemAPlayerZhuangBei(param1.id) || ItemType.isItemAShiZhuang(param1.id) || ItemFactory.isItemAYuLian(param1.id) || ItemFactory.isItemAHuiZhang(param1.id))
         {
            MDialog.showMessageDialog("只能放入角色装备进行转换",stage);
            return false;
         }
         if(param1.position <= 0)
         {
            MDialog.showMessageDialog("请先将装备卸下到背包再操作",stage);
            return false;
         }
         _loc2_ = param1 as EqpData;
         if(!_loc2_)
         {
            MDialog.showMessageDialog("装备数据异常",stage);
            return false;
         }
         this._convertedItemId = this.getConvertedItemId(_loc2_.id);
         if(this._convertedItemId <= 0 || this._convertedItemId == _loc2_.id)
         {
            MDialog.showMessageDialog("该装备无法转换为当前职业对应装备",stage);
            return false;
         }
         if(!ItemFactory.createSingleItem(this._convertedItemId))
         {
            MDialog.showMessageDialog("目标装备不存在，无法转换！",stage);
            return false;
         }
         this._itemData = _loc2_;
         this._itemDropBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = false;
         this.updateView();
         return true;
      }
      
      private function getConvertedItemId(param1:int) : int
      {
         var _loc2_:int = int(API.dataCenter.stats.job / 100);
         var _loc3_:int = param1 % 10;
         if(_loc2_ < 1 || _loc2_ > 4)
         {
            return 0;
         }
         if(_loc3_ == 0 || _loc3_ == _loc2_)
         {
            return 0;
         }
         return int(param1 / 10) * 10 + _loc2_;
      }
      
      private function updateView() : void
      {
         var _loc4_:EqpData = null;
         var _loc1_:String = StringTool.getItemString(COST_ITEM_ID);
         var _loc2_:int = int(API.dataCenter.isBagExistItem(COST_ITEM_ID));
         var _loc5_:int = this.getConsumeItemCount(this._itemData);
         var _loc3_:String = "#ff0000";
         this._materialBox.itemCell.itemData = ItemFactory.createSingleItem(COST_ITEM_ID);
         this._materialBox.label.text = "";
         this._materialBox.itemCell.label = _loc2_ + "";
         _loc3_ = _loc2_ >= _loc5_ ? "#00ff00" : "#ff0000";
         this._materialBox.applyGrayFilter(_loc2_ < _loc5_);
         this._materialCostLabel.htmlText = this._itemData ? "<font color=\'#ff9100\'>每次操作消耗" + _loc1_ + "</font><font color=\'#00ff00\'>" + _loc5_ + "</font><font color=\'#ff9100\'>个</font>" : "<font color=\'#ff9100\'>每次操作消耗" + _loc1_ + "，<br/>数量随装备品级变化</font>";
         this._itemDropBox.itemCell.itemData = this._itemData;
         _loc4_ = this._itemData && this._convertedItemId > 0 ? this.createPreviewEquipData(this._itemData,this._convertedItemId) : null;
         this._itemDropBox.resultCell.itemData = _loc4_;
         this._descTextField.setText("<font color=\'#ff9100\'>装备转换说明：<br/></font><font color=\'#ffffff\'>1：放入背包中的旧职业装备<br/>2：将其转换为当前职业对应装备<br/>3：仅改变装备，其他状态保持不变</font>");
         if(this._itemData && this._convertedItemId > 0)
         {
            this._resultTextField.htmlText = "当前职业：<font color=\'#00ff00\'>" + JobTool.getJobName(API.dataCenter.stats.job) + "</font><br/><br/>原装备：<font color=\'#00ff00\'>" + this._itemData.name + "</font><br/>目标装备：<font color=\'#00ff00\'>" + StringTool.getItemString(this._convertedItemId) + "</font>";
         }
         else
         {
            this._resultTextField.htmlText = "当前职业：<font color=\'#00ff00\'>" + JobTool.getJobName(API.dataCenter.stats.job) + "</font><br/><br/>请放入一件需要转换为当前职业的装备。";
         }
      }
      
      private function getConsumeItemCount(param1:EqpData) : int
      {
         var _loc2_:int = 1;
         if(param1)
         {
            if(Boolean(param1.mythForgeCount) && param1.mythForgeCount > 0 || Boolean(param1.mythSkillId) && param1.mythSkillId > 0 || Boolean(param1.mythWuxing) && param1.mythWuxing > 0 || CocoEquip.normalizeAptitude(param1.aptitude) >= CocoEquip.APTITUDE_MYTH)
            {
               return 10;
            }
            _loc2_ = CocoEquip.normalizeAptitude(param1.aptitude);
         }
         return _loc2_ < 1 ? 1 : _loc2_;
      }
      
      private function createPreviewEquipData(param1:EqpData, param2:int) : EqpData
      {
         var _loc3_:CocoEquip = null;
         var _loc4_:EqpData = null;
         if(param1._equip)
         {
            _loc3_ = new CocoEquip(param2,param1.position);
            _loc3_.moneyType = param1._equip.moneyType;
            _loc3_.canTrade = param1._equip.canTrade;
            _loc3_.expiration = param1._equip.expiration;
            _loc3_.uniqueId = param1._equip.uniqueId;
            _loc3_.owner = param1._equip.owner;
            _loc3_.aptitude = param1._equip.aptitude;
            _loc3_.maxEndure = param1._equip.maxEndure;
            _loc3_.endure = param1._equip.endure;
            _loc3_.baseAttrType = param1._equip.baseAttrType;
            _loc3_.baseAttrValue = param1._equip.baseAttrValue;
            _loc3_.bornAttrValue = param1._equip.bornAttrValue;
            _loc3_.strengthValue = param1._equip.strengthValue;
            _loc3_.plusAttrList = param1._equip.plusAttrList ? param1._equip.plusAttrList.concat() : [];
            _loc3_.forgeAdditiveRatio = param1._equip.forgeAdditiveRatio;
            _loc3_.taleAttrType = param1._equip.taleAttrType;
            _loc3_.taleAttrValue = param1._equip.taleAttrValue;
            _loc3_.specialAttrList = param1._equip.specialAttrList ? param1._equip.specialAttrList.concat() : [];
            _loc3_.specialLevel = param1._equip.specialLevel;
            _loc3_.specialEffectType = param1._equip.specialEffectType;
            _loc3_.afterimageFlag = param1._equip.afterimageFlag;
            _loc3_.inlayList = param1._equip.inlayList ? param1._equip.inlayList.concat() : [];
            _loc3_.strengthLevel = param1._equip.strengthLevel;
            _loc3_.strengthInfo = param1._equip.strengthInfo ? param1._equip.strengthInfo.concat() : [];
            _loc3_.crashTime = param1._equip.crashTime;
            _loc3_.carve_id = param1._equip.carve_id;
            _loc3_.carve_type = param1._equip.carve_type;
            _loc3_.carve_value = param1._equip.carve_value;
            _loc3_.stageup120Persent = param1._equip.stageup120Persent;
            _loc3_.reforgeTime = param1._equip.reforgeTime;
            _loc4_ = ItemFactory.IItem2ItemData(_loc3_) as EqpData;
            if(_loc4_)
            {
               _loc4_.putOn = param1.putOn;
               _loc4_.locked = param1.locked;
               return _loc4_;
            }
         }
         _loc4_ = new EqpData(param2);
         _loc4_.moneyType = param1.moneyType;
         _loc4_.position = param1.position;
         _loc4_.expiration = param1.expiration;
         _loc4_.canTrade = param1.canTrade;
         _loc4_.crashTime = param1.crashTime;
         _loc4_.putOn = param1.putOn;
         _loc4_.locked = param1.locked;
         _loc4_.aptitude = param1.aptitude;
         _loc4_.endure = param1.endure;
         _loc4_.maxEndure = param1.maxEndure;
         _loc4_.baseAttrType = param1.baseAttrType;
         _loc4_.baseAttrValue = param1.baseAttrValue;
         _loc4_.bornAttrValue = param1.bornAttrValue;
         _loc4_.strengthValue = param1.strengthValue;
         _loc4_.plusAttrList = param1.plusAttrList ? param1.plusAttrList.concat() : null;
         _loc4_.specialAttrList = param1.specialAttrList ? param1.specialAttrList.concat() : null;
         _loc4_.inlayList = param1.inlayList ? param1.inlayList.concat() : null;
         _loc4_.strengthLevel = param1.strengthLevel;
         _loc4_.strengthInfo = param1.strengthInfo ? param1.strengthInfo.concat() : null;
         _loc4_.carve_id = param1.carve_id;
         _loc4_.carve_type = param1.carve_type;
         _loc4_.carve_value = param1.carve_value;
         _loc4_.forgeAdditiveRatio = param1.forgeAdditiveRatio;
         _loc4_.taleAttrType = param1.taleAttrType;
         _loc4_.taleAttrValue = param1.taleAttrValue;
         _loc4_.specialLevel = param1.specialLevel;
         _loc4_.specialEffectType = param1.specialEffectType;
         _loc4_.afterimageFlag = param1.afterimageFlag;
         _loc4_.stageup120Persent = param1.stageup120Persent;
         _loc4_.reforgeTime = param1.reforgeTime;
         return _loc4_;
      }
      
      private function startHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         if(!this._itemData)
         {
            API.ui.addNotice("请先放入需要转换的装备");
            return;
         }
         _loc3_ = this.getConsumeItemCount(this._itemData);
         if(int(API.dataCenter.isBagExistItem(COST_ITEM_ID)) < _loc3_)
         {
            API.ui.addNotice("材料不足，无法进行装备转换");
            return;
         }
         _loc2_ = StringTool.getItemString(this._convertedItemId);
         MDialog.showMessageDialog("确定要将该装备转换为[" + _loc2_ + "]吗？",stage,this.confirmConvert,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function confirmConvert(param1:int) : void
      {
         if(param1 == MDialog.OK && this._itemData)
         {
            API.client.requestEquipJobConvert(this._itemData.position);
         }
      }
      
      private function cancelHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(param1);
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         var _loc2_:ItemData = null;
         if(this._itemData)
         {
            _loc2_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(this._itemData.position,0));
            if(!_loc2_ || this.getConvertedItemId(_loc2_.id) <= 0)
            {
               this.backItemToEquip();
               return;
            }
            this._itemData = _loc2_ as EqpData;
            this._convertedItemId = this.getConvertedItemId(this._itemData.id);
         }
         this.updateView();
      }
   }
}

