package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipPropLianZhiPanel extends MUIComponent implements IEquipWindow
   {
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _leftBtn:MButton3;
      
      private var _propBox:MUIComponent;
      
      private var _configInfo:Object;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _itemData:EqpData;
      
      private var _upgradeBtn:MButton3;
      
      private var _oldPropLabel:MLabel;
      
      private var _textField:TextArea2;
      
      private var _label1:MLabel;
      
      private var _descField:TextArea2;
      
      public var isWashProp:Boolean;
      
      private var _newPropLabel:MLabel;
      
      private var _itemBox:ItemDropBox;
      
      private var _isSuccess:Boolean;
      
      private var _rightBtn:MButton3;
      
      public function EquipPropLianZhiPanel()
      {
         super();
      }
      
      private function getBaseAttrName(param1:int) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      private function drawPropView(param1:Array, param2:Array = null) : void
      {
         var _loc6_:uint = 0;
         var _loc7_:String = null;
         var _loc8_:Object = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:FormItem2 = null;
         var _loc12_:FormItem2 = null;
         var _loc13_:Object = null;
         var _loc14_:int = 0;
         var _loc15_:MLabel = null;
         this._propBox.removeAllChildren();
         this._oldPropLabel.visible = this._newPropLabel.visible = this._propBox.visible = true;
         this._descField.visible = false;
         var _loc3_:int = param1 ? int(param1.length) : 0;
         var _loc4_:Number = 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = 16711680;
            _loc7_ = "";
            _loc8_ = param1[_loc5_];
            _loc9_ = this.getBaseAttrName(_loc8_.subAttrType);
            _loc10_ = " ";
            if(param2)
            {
               _loc13_ = param2[_loc5_];
               _loc14_ = ItemFactory.getEquipMaxPropValue(this._itemData.id,this._itemData.stage,_loc8_.subAttrType);
               _loc10_ = "+" + _loc13_.subArrtValue;
               if(_loc13_.subArrtValue < _loc8_.subArrtValue)
               {
                  _loc6_ = UIConfig.UI_RED;
                  _loc7_ = "↓";
               }
               else if(_loc13_.subArrtValue > _loc8_.subArrtValue)
               {
                  if(_loc13_.subArrtValue < _loc14_)
                  {
                     _loc6_ = UIConfig.UI_GREEN;
                     _loc7_ = "↑";
                  }
                  else
                  {
                     _loc6_ = UIConfig.UI_GREEN;
                     _loc7_ = "★";
                  }
               }
               else if(_loc13_.subArrtValue >= _loc14_)
               {
                  _loc6_ = UIConfig.UI_GREEN;
                  _loc7_ = "★";
               }
               else
               {
                  _loc6_ = UIConfig.UI_WHITE;
               }
            }
            _loc11_ = BaseUtil.getFormItem(_loc9_,[16777215,16777215],[70,45],true);
            _loc11_.titleLabel.align = "right";
            _loc11_.contentText = "" + _loc8_.subArrtValue;
            _loc11_.x = 0;
            _loc11_.y = _loc4_;
            this._propBox.addChild(_loc11_);
            _loc12_ = BaseUtil.getFormItem(_loc9_,[16773120,_loc6_],[70,45],true);
            _loc12_.titleLabel.align = "right";
            _loc12_.contentText = _loc10_;
            _loc12_.x = _loc11_.width + 5;
            _loc12_.y = _loc4_;
            this._propBox.addChild(_loc12_);
            if(_loc7_)
            {
               _loc15_ = BaseUtil.getLabel(_loc7_,_loc6_);
               _loc15_.setPosition(_loc12_.x + _loc12_.width,_loc4_ - 2);
               this._propBox.addChild(_loc15_);
            }
            _loc4_ += 20;
            _loc5_++;
         }
      }
      
      private function drawViewNow() : void
      {
         this._itemBox.itemCell.itemData = this._itemData;
         this._configInfo = this.getPropRestCfg(this.isWashProp);
         this._caiLiao1.itemCell.label = this._configInfo.needItemCnt + "";
         if(this._itemData)
         {
            this.drawPropView(this._itemData.plusAttrList);
         }
         this.updateXingYunRatio();
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this._isSuccess)
         {
            return;
         }
         if(this._itemData)
         {
            _loc1_ = this._itemData.position;
            _loc2_ = this._itemData.id;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as EqpData;
            if(!this._itemData || this._itemData.id != _loc2_)
            {
               this.backItemToEquip();
               return;
            }
         }
         this.drawViewNow();
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         setSize(350,349);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         addChild(this._itemBox);
         addChild(this._itemBox);
         this._oldPropLabel = BaseUtil.getLabel(LangUtil.get("EQUIPPROPLIANZHIPANEL_OLD_PROP_LABEL"));
         this._oldPropLabel.adjustContent = false;
         this._oldPropLabel.width = 108;
         this._oldPropLabel.setPosition(this._itemBox.x + this._itemBox.width + 20,20);
         addChild(this._oldPropLabel);
         this._newPropLabel = BaseUtil.getLabel(LangUtil.get("EQUIPPROPLIANZHIPANEL_NEW_PROP_LABEL"),16773120);
         this._newPropLabel.adjustContent = false;
         this._newPropLabel.width = 108;
         this._newPropLabel.setPosition(this._oldPropLabel.x + this._oldPropLabel.width + 80,this._oldPropLabel.y);
         addChild(this._newPropLabel);
         this._propBox = new MUIComponent();
         this._propBox.setPosition(this._itemBox.x + this._itemBox.width,this._oldPropLabel.y + this._oldPropLabel.height + 3);
         this._propBox.setSize(244,127);
         addChild(this._propBox);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.leading = 4;
         this._descField.paddingBottom = this._descField.paddingTop = 0;
         this._descField.setPosition(this._propBox.x + 3,UIConfig.CONTENT_GAP);
         this._descField.setSize(244,180);
         addChild(this._descField);
         _loc1_ = new LineHPicF();
         _loc1_.width = this._propBox.width - UIConfig.CONTENT_GAP;
         _loc1_.x = this._propBox.x + UIConfig.CONTENT_GAP;
         _loc1_.y = this._itemBox.y + this._itemBox.height - 2;
         addChild(_loc1_);
         this._label1 = BaseUtil.getLabel("",16748800);
         this._label1.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 4);
         this._label1.setSize(width - UIConfig.CONTENT_GAP * 2,20);
         this._label1.align = "center";
         this._label1.adjustContent = false;
         addChild(this._label1);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label1.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label1.y + this._label1.height + 4);
         this._caiLiaoBox.setSkin(MPane_background);
         addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(true);
         this._caiLiao1.setSize(60,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._caiLiao1.applyGrayFilter(true);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(240,60);
         var _loc2_:TextFormat = this._textField.textFormat;
         _loc2_.color = 16777215;
         _loc2_.leading = 4;
         this._textField.textFormat = _loc2_;
         this._textField.setPosition(90,23);
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._caiLiaoBox.addChild(this._textField);
         this._upgradeBtn = BaseUtil.getButton(CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[0],this.upgradeHandler);
         this._upgradeBtn.isScale9Grid = false;
         this._upgradeBtn.width = UIConfig.btn_width_four;
         this._upgradeBtn.x = (_width - this._upgradeBtn.width) / 2;
         this._upgradeBtn.y = _height - this._upgradeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._upgradeBtn);
         this._leftBtn = BaseUtil.getButton(LangUtil.get("EQUIPLIANZHIWINDOW_SAVE_BUTTON_NAME"),this.clicLeftBtnHandler);
         this._leftBtn.isScale9Grid = false;
         this._leftBtn.width = UIConfig.btn_width_four;
         this._leftBtn.x = 100;
         this._leftBtn.y = this._upgradeBtn.y;
         addChild(this._leftBtn);
         this._rightBtn = BaseUtil.getButton(LangUtil.get("COMMON_CANCEL"),this.clickRightBtnHandler);
         this._rightBtn.isScale9Grid = false;
         this._rightBtn.width = UIConfig.btn_width_four;
         this._rightBtn.x = _width - this._rightBtn.width - 100;
         this._rightBtn.y = this._upgradeBtn.y;
         addChild(this._rightBtn);
         this._leftBtn.visible = this._rightBtn.visible = false;
      }
      
      private function upgradeHandler(param1:Event) : void
      {
         this.submitToHandle();
      }
      
      public function showView() : void
      {
         this._oldPropLabel.visible = this._newPropLabel.visible = this._propBox.visible = false;
         this._descField.visible = true;
         this._itemBox.itemCell.itemData = this._itemData;
         if(this.isWashProp)
         {
            this._label1.text = LangUtil.get("EQUIPPROPLIANZHIPANEL_PROP_WASH_LABEL");
         }
         var _loc1_:String = "";
         this._configInfo = this.getPropRestCfg(this.isWashProp);
         _loc1_ = StringTool.getItemString(this._configInfo.needItemId);
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         this._caiLiao1.label.text = _loc1_;
         this._descField.htmlText = CN.replaceString(LangUtil.get("EQUIPPROPLIANZHIPANEL_PROP_WASH_DESC"),_loc1_);
         this.updateXingYunRatio();
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = this._itemBox.dropBtn;
         if(_loc2_.text == CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1])
         {
            this.backItemToEquip();
            this.updateXingYunRatio();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("UpShelfCursor");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.validateItem;
         }
      }
      
      public function operationResultHandler(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         this._isSuccess = true;
         this._upgradeBtn.visible = false;
         this._leftBtn.visible = this._rightBtn.visible = true;
         if(this._itemData)
         {
            _loc2_ = this._itemData.plusAttrList;
            _loc3_ = param1[1];
            if(this.isWashProp)
            {
               this.drawPropView(_loc2_,_loc3_);
            }
         }
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      public function submitToHandle() : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(this._itemData.reqLevel < EquipManager.EQUIP_PROP_LIMIT_LEVEL)
         {
            MDialog.showMessageDialog(CN.replaceString(LangUtil.get("MENGHUAN_PROP_RESET_LEVEL_LIMIT"),EquipManager.EQUIP_PROP_LIMIT_LEVEL),stage);
            this._itemData = null;
         }
         if(this._configInfo.needMoney > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         if(this._configInfo.needItemCnt > this._caiLiao1.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.needItemId)));
            return;
         }
         if(this.isWashProp)
         {
            EquipManager.getInstance().showLoadingBar(LangUtil.get("EQUIPLIANZHIWINDOW_WASH_PROP"),this.strengthEquip);
            ProgressView.showProgress(this.parent);
         }
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc1_:String = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = _loc1_.replace("￥",this._configInfo.needMoney < API.dataCenter.cocoNuts ? this._configInfo.needMoney : "<font color=\'#ff0000\'>" + this._configInfo.needMoney + "</font>");
            _loc2_ = int(this._configInfo.prob);
            _loc3_ = _loc2_ + "";
            _loc1_ = _loc1_.replace("$",_loc3_);
            if(this._caiLiao1.count >= this._configInfo.needItemCnt)
            {
               this._caiLiao1.applyGrayFilter(false);
            }
            else
            {
               this._caiLiao1.applyGrayFilter(true);
            }
         }
         else
         {
            _loc1_ = _loc1_.replace("￥",0);
            _loc1_ = _loc1_.replace("$",0);
         }
         this._textField.htmlText = _loc1_;
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if(ItemType.isItemADaZaoZhuangBei(param1.id))
            {
               if(ItemType.isItemAShiZhuang(param1.id))
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_7[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_7[1]),stage);
                  return false;
               }
               if(ItemFactory.isItemAYuLian(param1.id))
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_7[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_7[2]),stage);
                  return false;
               }
               if(ItemFactory.isItemAHuiZhang(param1.id))
               {
                  MDialog.showMessageDialog(LangUtil.get("HUIZHANG_STRENGTH_FAIL_PROMPT"),stage);
                  return false;
               }
               if(param1.crashTime > 0)
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]),stage);
                  return false;
               }
               if(EqpData(param1).aptitude == CocoEquip.APTITUDE_WHITE && this.isWashProp)
               {
                  MDialog.showMessageDialog(LangUtil.get("EQUIPLIANZHIWINDOW_WHITE_EQIP_NOT_WASH"),stage);
                  return false;
               }
               if(param1.reqLevel < EquipManager.EQUIP_PROP_LIMIT_LEVEL)
               {
                  MDialog.showMessageDialog(CN.replaceString(LangUtil.get("MENGHUAN_PROP_RESET_LEVEL_LIMIT"),EquipManager.EQUIP_PROP_LIMIT_LEVEL),stage);
                  return false;
               }
               this._itemData = param1 as EqpData;
               this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               this.drawViewNow();
               return true;
            }
            MDialog.showMessageDialog(CN.EQUIP_STRENGTH_FAIL_PROMPT_1,stage);
         }
         return false;
      }
      
      private function getPropRestCfg(param1:Boolean) : Object
      {
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["plus",param1 ? "washvalue" : "addcnt"]);
         var _loc4_:Object = new Object();
         _loc4_.needItemId = _loc3_.needItemId;
         if(this._itemData)
         {
            _loc5_ = ObjectAccessor.getFromObject(_loc3_,["need","stage" + this._itemData.stage]);
            _loc6_ = "plus" + this._itemData.plusAttrList.length;
            _loc7_ = ObjectAccessor.getFromObject(_loc5_,[_loc6_]);
            if(_loc7_)
            {
               _loc4_.needItemCnt = _loc7_.needItemCnt;
            }
            else
            {
               _loc4_.needItemCnt = 0;
            }
            _loc4_.prob = 100;
            _loc4_.needMoney = _loc5_.needMoney;
         }
         else
         {
            _loc4_.prob = 0;
            _loc4_.needItemCnt = 0;
            _loc4_.needMoney = 0;
         }
         return _loc4_;
      }
      
      private function clicLeftBtnHandler(param1:Event) : void
      {
         if(!this._itemData)
         {
            return;
         }
         this._isSuccess = false;
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = this._rightBtn.visible = false;
         if(this.isWashProp)
         {
            API.client.requestSelectPlusValue(this._itemData.position,true);
         }
         this._caiLiao1.hasItem();
      }
      
      private function clickRightBtnHandler(param1:Event) : void
      {
         if(!this._itemData)
         {
            return;
         }
         this._isSuccess = false;
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = this._rightBtn.visible = false;
         if(this.isWashProp)
         {
            API.client.requestSelectPlusValue(this._itemData.position,false);
         }
         this.drawPropView(this._itemData.plusAttrList);
         this._caiLiao1.hasItem();
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this.parent);
         if(this.isWashProp)
         {
            API.client.requestWashPlusValue(this._itemData.position,0);
         }
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._isSuccess = false;
         this._caiLiao1.itemCell.label = " ";
         this._oldPropLabel.visible = this._newPropLabel.visible = this._propBox.visible = false;
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = this._rightBtn.visible = false;
         this._descField.visible = true;
         this._propBox.removeAllChildren();
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
      }
   }
}

