package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ShouLiJianTiShengWindow extends UIWindow
   {
      
      private var _cancelBtn:MButton3;
      
      private var _pingjiField:FormItem2;
      
      private var _tiShengAllBtn:MButton3;
      
      private var _shuLianDuField:FormItem2;
      
      private var _tiShengBtn:MButton3;
      
      private var _nameField:FormItem2;
      
      private var _promptLabel:MLabel;
      
      private var _levelField:FormItem2;
      
      private var _itemBox:ItemCaiLiaoBox;
      
      public function ShouLiJianTiShengWindow()
      {
         super(340,205,true);
         title = CN.SHOU_LI_JIAN_TISHENG_WINDOW_TITLE;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      private function initView() : void
      {
         var _loc2_:ItemData = null;
         var _loc3_:String = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"AnQi");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,"common");
         if(_loc1_)
         {
            _loc2_ = ItemFactory.createSingleItem(_loc1_.speedUp.needItemId);
            this._itemBox.itemCell.itemData = _loc2_;
            this._itemBox.label.text = _loc2_.name;
            _loc3_ = CN.SHOU_LI_JIAN_TI_SHENG_PROMPT_STR.replace("[num]",_loc1_.speedUp.addMaster);
            _loc3_ = _loc3_.replace("[name]",_loc2_.name);
            this._promptLabel.text = _loc3_;
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         this._itemBox = new ItemCaiLiaoBox(true);
         this._itemBox.setPosition(_contentBg.x + UIConfig.BORDER_GAP,_contentBg.y + UIConfig.BORDER_GAP);
         this._itemBox.setSize(88,92);
         addChild(this._itemBox);
         this._nameField = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_JIAN_NAME,[16748800,16777215],[74,80]);
         this._nameField.x = this._itemBox.x + this._itemBox.width + 20;
         this._nameField.y = this._itemBox.y;
         addChild(this._nameField);
         this._pingjiField = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_PIN_JIE,[16748800,16777215],[74,80]);
         this._pingjiField.x = this._nameField.x;
         this._pingjiField.y = this._nameField.y + this._nameField.height + 4;
         addChild(this._pingjiField);
         this._levelField = BaseUtil.getFormItem(CN.SHOU_LI_JIAN_TISHENG_WINDOW_LEVEL,[16748800,16777215],[74,80]);
         this._levelField.x = this._nameField.x;
         this._levelField.y = this._pingjiField.y + this._pingjiField.height + 4;
         addChild(this._levelField);
         this._shuLianDuField = BaseUtil.getFormItem(CN.SHOU_LI_JIAN_TISHENG_WINDOW_SHULIAN_DU,[16748800,16777215],[74,128]);
         this._shuLianDuField.x = this._nameField.x;
         this._shuLianDuField.y = this._levelField.y + this._levelField.height + 4;
         addChild(this._shuLianDuField);
         _loc1_ = new LineHPicF();
         _loc1_.width = _contentBg.width - this._itemBox.width - 30;
         _loc1_.x = this._nameField.x;
         _loc1_.y = this._shuLianDuField.y + this._shuLianDuField.height + 4;
         addChild(_loc1_);
         this._promptLabel = BaseUtil.getLabel(CN.SHOU_LI_JIAN_TI_SHENG_PROMPT_STR,UIConfig.UI_GREEN);
         this._promptLabel.adjustContent = false;
         this._promptLabel.align = "right";
         this._promptLabel.width = 308;
         this._promptLabel.setPosition(_contentBg.x + 5,_loc1_.y + 4);
         addChild(this._promptLabel);
         this._tiShengBtn = BaseUtil.getButton(CN.SHOU_LI_JIAN_TISHENG_WINDOW_KAISHI_TISU,this.tiShengHandler);
         this._tiShengBtn.x = 20;
         this._tiShengBtn.isDelay = true;
         this._tiShengBtn.y = _height - this._tiShengBtn.height - UIConfig.BORDER_GAP;
         addChild(this._tiShengBtn);
         this._tiShengAllBtn = BaseUtil.getButton(CN.SHOU_LI_JIAN_TISHENG_WINDOW_USE_ALL,this.tiShengAllHandler);
         this._tiShengAllBtn.x = (_width - this._tiShengAllBtn.width) / 2;
         this._tiShengAllBtn.y = this._tiShengBtn.y;
         addChild(this._tiShengAllBtn);
         this._cancelBtn = BaseUtil.getButton(CN.COMMON_CANCEL,this.cancelHandler);
         this._cancelBtn.x = _width - this._cancelBtn.width - 20;
         this._cancelBtn.y = this._tiShengBtn.y;
         addChild(this._cancelBtn);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
         this.initView();
      }
      
      public function updateView(param1:int, param2:int, param3:int) : void
      {
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc4_:Object = JingMaiSource.getInstance().getShouLiJianConfigure(param1);
         if(_loc4_)
         {
            this._nameField.contentText = _loc4_.name;
            this._pingjiField.contentText = param1 + CN.SHOULIJIAN_PANEL_JIE;
            this._levelField.contentText = param2 + "/" + JingMaiSource.getInstance().getMaxShouLiJianLevel(param1) + LangUtil.get("QUEST_ITEMHAND_PETCELL");
            _loc5_ = JingMaiSource.getInstance().getShouLiJianLevel(param1,param2);
            _loc6_ = _loc4_.levels[_loc5_];
            if(_loc6_)
            {
               this._shuLianDuField.contentText = param3 + "/" + _loc6_.master_max;
            }
            else
            {
               this._shuLianDuField.contentText = param3 + "/?";
            }
            this._tiShengBtn.enabled = this._tiShengAllBtn.enabled = !JingMaiSource.getInstance().isShouLiJianFull;
         }
         else
         {
            this._nameField.contentText = " ";
            this._pingjiField.contentText = " ";
            this._shuLianDuField.contentText = " ";
            this._tiShengBtn.enabled = this._tiShengAllBtn.enabled = false;
         }
         this.itemDataChangedHandler(null);
      }
      
      public function sureToTiShengAll(param1:Object) : void
      {
         API.client.requestAnQi_SpeedUp(true);
      }
      
      private function tiShengHandler(param1:MouseEvent) : void
      {
         if(JingMaiSource.getInstance().isShouLiJianFull)
         {
            API.ui.addNotice(CN.SHOU_LI_JIAN_TISHENG_WINDOW_BUXUYAO_TISHENG);
         }
         else
         {
            API.client.requestAnQi_SpeedUp(false);
         }
      }
      
      private function cancelHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function itemDataChangedHandler(param1:Event) : void
      {
         this._itemBox.hasItem();
         this._itemBox.itemCell.label = this._itemBox.count + "";
         if(this._itemBox.count < 1)
         {
            this._tiShengBtn.enabled = this._tiShengAllBtn.enabled = false;
         }
         else
         {
            this._tiShengBtn.enabled = this._tiShengAllBtn.enabled = !JingMaiSource.getInstance().isShouLiJianFull;
         }
      }
      
      private function tiShengAllHandler(param1:MouseEvent) : void
      {
         var _loc2_:FamillyPopUpWindow = null;
         if(JingMaiSource.getInstance().isShouLiJianFull)
         {
            API.ui.addNotice(CN.SHOU_LI_JIAN_TISHENG_WINDOW_BUXUYAO_TISHENG);
         }
         else
         {
            _loc2_ = FamillyPopUpWindow.popUpWindow(CN.SHOU_LI_JIAN_TISHENG_WINDOW_USE_ALL_OK,null,this.sureToTiShengAll);
            _loc2_.title = CN.SHOU_LI_JIAN_TISHENG_WINDOW_ZHUYI;
         }
      }
   }
}

