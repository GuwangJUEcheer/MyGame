package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class EquipJinJieWindow extends UIWindow
   {
      
      private var equipData:Object;
      
      private var cancelBtn:MButton3;
      
      private var srcEquipPos:int;
      
      private var toolTipBtn:MToolTipText;
      
      private var caiLiao1:ItemCaiLiaoBox;
      
      private var caiLiao2:ItemCaiLiaoBox;
      
      private var caiLiao1CheckBox:MCheckBox;
      
      private var caiLiao2CheckBox:MCheckBox;
      
      private var okBtn:MButton3;
      
      private var descTf:TextArea2;
      
      private var dstEquipId:int;
      
      private var srcEquipId:int;
      
      private var jinJieManger:EquipJinJieManager = EquipJinJieManager.getInstance();
      
      private var dstEquip:ItemCaiLiaoBox;
      
      private var srcEquip:ItemCaiLiaoBox;
      
      private var jinDuBar:MBar;
      
      private var caiLiao1Pos:int;
      
      private var caiLiao2Pos:int;
      
      public function EquipJinJieWindow()
      {
         super(360,407,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         UIConfig.isEnableDrag = true;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         this.caiLiao1CheckBox.removeEventListener(MouseEvent.CLICK,this.__clickChenkBoxHandler);
         this.caiLiao2CheckBox.removeEventListener(MouseEvent.CLICK,this.__clickChenkBoxHandler);
         this.okBtn.removeEventListener(MouseEvent.CLICK,this.okHandler);
         this.cancelBtn.removeEventListener(MouseEvent.CLICK,this.cancelHandler);
         super.onCloseBtnClick(param1);
      }
      
      private function validateItem() : void
      {
         var _loc1_:int = 1;
         var _loc2_:int = this.jinJieManger.needItemId_1;
         if(_loc2_ <= 0)
         {
            return;
         }
         var _loc3_:int = int(API.dataCenter.isBagExistItem(_loc2_));
         this.caiLiao1.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc1_)
         {
            this.caiLiao1.applyGrayFilter();
            this.caiLiao1Pos = -1;
            this.caiLiao1CheckBox.enabled = false;
            this.caiLiao1CheckBox.selected = false;
         }
         else
         {
            this.caiLiao1.applyGrayFilter(false);
            this.caiLiao1CheckBox.enabled = true;
         }
         var _loc4_:int = 1;
         var _loc5_:int = this.jinJieManger.needItemId_2;
         if(_loc5_ <= 0)
         {
            return;
         }
         _loc3_ = int(API.dataCenter.isBagExistItem(_loc5_));
         this.caiLiao2.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc4_)
         {
            this.caiLiao2.applyGrayFilter();
            this.caiLiao2Pos = -1;
            this.caiLiao2CheckBox.enabled = false;
            this.caiLiao2CheckBox.selected = false;
         }
         else
         {
            this.caiLiao2.applyGrayFilter(false);
            this.caiLiao2CheckBox.enabled = true;
         }
      }
      
      override protected function onDatReady() : void
      {
         var _loc1_:String = null;
         this.updateView();
         if(!this.toolTipBtn)
         {
            _loc1_ = CN.replaceString(LangUtil.get("EQUIP_SHENGJIE_TIP"),StringTool.getItemString(this.jinJieManger.needItemId_2));
            this.toolTipBtn = MToolTipText.createToolTip(API.stage,this.caiLiao2CheckBox,_loc1_);
         }
      }
      
      private function okHandler(param1:MouseEvent) : void
      {
         if(this.jinJieManger.currPercent >= 100)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("EQP_JINJIE_MAX_TIP")));
            return;
         }
         if(this.srcEquipPos > 0 && (this.caiLiao1Pos > 0 || this.caiLiao2Pos > 0))
         {
            if(this.caiLiao1Pos > 0)
            {
               API.client.requestStage120(this.srcEquipPos,this.caiLiao1Pos);
            }
            else
            {
               API.client.requestStage120(this.srcEquipPos,this.caiLiao2Pos);
            }
         }
         else
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIP_SHENGJIE_TISHI")));
         }
      }
      
      public function setData(param1:Object) : void
      {
         if(param1)
         {
            UIConfig.isEnableDrag = false;
            this.equipData = param1;
            this.srcEquipId = param1.itemId;
            this.dstEquipId = param1.nextId;
            this.srcEquipPos = param1.position;
            this.jinJieManger.currPercent = param1.stageup120Persent;
            this.updateView();
         }
         else
         {
            this.srcEquipId = -1;
            this.dstEquipId = -1;
            this.srcEquipPos = -1;
         }
      }
      
      public function updateView() : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(this.srcEquipId > 0)
         {
            this.srcEquip.itemCell.itemData = this.equipData as ItemData;
         }
         if(this.dstEquipId)
         {
            this.dstEquip.itemCell.itemData = ItemFactory.getEquipUpgradeItemData(EqpData(this.equipData));
         }
         var _loc1_:int = this.jinJieManger.needItemId_1;
         var _loc2_:int = this.jinJieManger.needItemId_2;
         if(_loc1_ > 0)
         {
            this.caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(_loc1_);
            this.caiLiao1CheckBox.name = String(_loc1_);
            _loc3_ = StringTool.getItemString(_loc1_);
         }
         if(_loc2_ > 0)
         {
            this.caiLiao2.itemCell.itemData = ItemFactory.createSingleItem(_loc2_);
            this.caiLiao2CheckBox.name = String(_loc2_);
            _loc4_ = StringTool.getItemString(_loc2_);
         }
         this.descTf.htmlText = CN.replaceString(LangUtil.get("EQUIP_SHENGJIE_DESC"),_loc3_,_loc4_);
         this.jinDuBar.setData(this.jinJieManger.currPercent,100);
         this.validateItem();
      }
      
      private function initUI() : void
      {
         var _loc1_:Sprite = null;
         var _loc3_:MLabel = null;
         this.descTf = new TextArea2();
         this.descTf.hasGlow = true;
         this.descTf.leading = 4;
         this.descTf.setSize(_contentBg.width - UIConfig.BORDER_GAP,100);
         this.descTf.setPosition(_contentBg.x + UIConfig.BORDER_GAP,_contentBg.y + UIConfig.BORDER_GAP);
         this.descTf.htmlText = "";
         addChild(this.descTf);
         _loc1_ = new MPane_background();
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = 115;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = this.descTf.y + this.descTf.height + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.color = UIConfig.UI_GREEN;
         _loc2_.bold = false;
         _loc2_.font = LangUtil.get("COMMON_FONT");
         this.jinDuBar = new MBarExpF();
         this.jinDuBar.labelText = LangUtil.get("EQUIP_SHENGJIE_JINDU");
         this.jinDuBar.showPercent = true;
         this.jinDuBar.labelFormat = _loc2_;
         this.jinDuBar.setLabelWidth(60);
         this.jinDuBar.width = 200;
         this.jinDuBar.x = _loc1_.width / 2 - this.jinDuBar.width / 2;
         this.jinDuBar.y = _loc1_.height - 30;
         _loc1_.addChild(this.jinDuBar);
         this.srcEquip = new ItemCaiLiaoBox(false);
         this.srcEquip.setPosition(this.jinDuBar.x,20);
         this.srcEquip.width = 60;
         this.srcEquip.label.text = LangUtil.get("EQUIP_SHENGJIE_SRC");
         _loc1_.addChild(this.srcEquip);
         this.dstEquip = new ItemCaiLiaoBox(false);
         this.dstEquip.width = 60;
         this.dstEquip.setPosition(this.jinDuBar.x + this.jinDuBar.width - this.dstEquip.width,20);
         this.dstEquip.label.text = LangUtil.get("EQUIP_SHENGJIE_DST");
         _loc1_.addChild(this.dstEquip);
         _loc3_ = BaseUtil.getLabel("");
         _loc3_.width = 100;
         _loc3_.adjustContent = false;
         _loc3_.setPosition(_contentBg.width / 2 - _loc3_.width / 2,_loc1_.y + _loc1_.height + UIConfig.BORDER_GAP + 5);
         _loc3_.htmlText = LangUtil.get("EQUIP_SHENGJIE_CAILIAO");
         addChild(_loc3_);
         this.caiLiao1 = new ItemCaiLiaoBox(true);
         this.caiLiao1.setPosition(this.srcEquip.x + 5,_loc3_.y + 5);
         this.caiLiao1.width = 60;
         this.caiLiao1.label.text = "";
         addChild(this.caiLiao1);
         this.caiLiao2 = new ItemCaiLiaoBox(false);
         this.caiLiao2.setPosition(this.dstEquip.x + 5,_loc3_.y + 5);
         this.caiLiao2.width = 60;
         this.caiLiao2.label.text = "";
         addChild(this.caiLiao2);
         this.caiLiao1CheckBox = new MCheckBoxF();
         this.caiLiao1CheckBox.textColor = UIConfig.UI_WHITE;
         this.caiLiao1CheckBox.x = this.caiLiao1.x + this.caiLiao1.width + UIConfig.BORDER_GAP;
         this.caiLiao1CheckBox.y = _loc3_.y + 35;
         this.caiLiao1CheckBox.text = "";
         this.caiLiao1CheckBox.addEventListener(MouseEvent.CLICK,this.__clickChenkBoxHandler);
         addChild(this.caiLiao1CheckBox);
         this.caiLiao2CheckBox = new MCheckBoxF();
         this.caiLiao2CheckBox.textColor = UIConfig.UI_WHITE;
         this.caiLiao2CheckBox.x = this.caiLiao2.x + this.caiLiao2.width + UIConfig.BORDER_GAP;
         this.caiLiao2CheckBox.y = _loc3_.y + 35;
         this.caiLiao2CheckBox.text = "";
         this.caiLiao2CheckBox.addEventListener(MouseEvent.CLICK,this.__clickChenkBoxHandler);
         addChild(this.caiLiao2CheckBox);
         this.okBtn = new MButtonF();
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.text = LangUtil.get("DATA_BTNTEXT_11");
         this.okBtn.x = this.srcEquip.x + 30;
         this.okBtn.y = 407 - this.okBtn.height - 5;
         addChild(this.okBtn);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.okHandler);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         this.cancelBtn.x = this.dstEquip.x + this.dstEquip.width - this.cancelBtn.width - 10;
         this.cancelBtn.y = 407 - this.cancelBtn.height - 5;
         addChild(this.cancelBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.cancelHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("EQUIP_SHENGJIE_100_120");
         this.jinJieManger.loadNeedEtc();
         this.initUI();
      }
      
      private function cancelHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(param1);
      }
      
      private function __clickChenkBoxHandler(param1:MouseEvent) : void
      {
         var _loc2_:IItem = null;
         switch(param1.target.name)
         {
            case String(this.jinJieManger.needItemId_1):
               if(param1.target.selected)
               {
                  this.caiLiao2CheckBox.selected = false;
                  this.caiLiao2Pos = -1;
                  _loc2_ = API.dataCenter.getItemById(this.jinJieManger.needItemId_1);
               }
               else
               {
                  this.caiLiao1Pos = -1;
               }
               break;
            case String(this.jinJieManger.needItemId_2):
               if(param1.target.selected)
               {
                  this.caiLiao1CheckBox.selected = false;
                  this.caiLiao1Pos = -1;
                  _loc2_ = API.dataCenter.getItemById(this.jinJieManger.needItemId_2);
               }
               else
               {
                  this.caiLiao2Pos = -1;
               }
         }
         if(this.jinJieManger.currPercent >= this.jinJieManger.jieXian)
         {
            this.toolTipBtn.removeTip();
         }
         else
         {
            this.caiLiao2CheckBox.selected = false;
         }
         if(this.caiLiao1CheckBox.selected)
         {
            if(_loc2_)
            {
               this.caiLiao1Pos = _loc2_.position;
            }
         }
         if(this.caiLiao2CheckBox.selected)
         {
            if(_loc2_)
            {
               this.caiLiao2Pos = _loc2_.position;
            }
         }
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
   }
}

