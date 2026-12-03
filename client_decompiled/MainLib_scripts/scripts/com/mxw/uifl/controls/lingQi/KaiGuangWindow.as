package com.mxw.uifl.controls.lingQi
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class KaiGuangWindow extends UIWindow
   {
      
      private var kaiGuangBtn:MButton3;
      
      private var lqManager:LingQiManager = LingQiManager.getInstance();
      
      private var kaiGuangTf:TextArea2;
      
      private var kgChuiCell:ItemCaiLiaoBox;
      
      private var kgShiCell:ItemCaiLiaoBox;
      
      public function KaiGuangWindow()
      {
         super(520,345,true);
         this.lqManager.loadCfg();
      }
      
      private function initUI() : void
      {
         var _loc1_:Sprite = null;
         _loc1_ = new MPane_background();
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = 63;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         var _loc2_:TextArea2 = new TextArea2();
         _loc2_.hasGlow = true;
         _loc2_.leading = 4;
         _loc2_.setSize(_loc1_.width,_loc1_.height);
         _loc2_.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         _loc2_.htmlText = LangUtil.get("KAIGUANG_WINDOW_DESC");
         _loc1_.addChild(_loc2_);
         var _loc3_:Sprite = new MPane_background();
         _loc3_.width = _loc1_.width;
         _loc3_.height = 226;
         _loc3_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc1_.y + _loc1_.height + 1;
         addChild(_loc3_);
         this.kaiGuangTf = new TextArea2();
         this.kaiGuangTf.hasGlow = true;
         this.kaiGuangTf.leading = 4;
         this.kaiGuangTf.setSize(_loc3_.width - 150,_loc3_.height);
         this.kaiGuangTf.setPosition(UIConfig.BORDER_GAP,10);
         this.kaiGuangTf.htmlText = LangUtil.get("KAIGUANG_WINDOW_Lable");
         _loc3_.addChild(this.kaiGuangTf);
         this.kgChuiCell = new ItemCaiLiaoBox(false);
         this.kgChuiCell.setPosition(this.kaiGuangTf.x + this.kaiGuangTf.width - 10,80);
         this.kgChuiCell.width = 60;
         this.kgChuiCell.label.text = "";
         _loc3_.addChild(this.kgChuiCell);
         this.kgShiCell = new ItemCaiLiaoBox(true);
         this.kgShiCell.setPosition(this.kgChuiCell.x + this.kgChuiCell.width + 10,80);
         this.kgShiCell.width = 60;
         this.kgShiCell.label.text = "";
         _loc3_.addChild(this.kgShiCell);
         this.kaiGuangBtn = new MButtonF();
         this.kaiGuangBtn.width = UIConfig.btn_width_four;
         this.kaiGuangBtn.text = LangUtil.get("KAIGUANG_WINDOW_LINGHUA_BTN");
         this.kaiGuangBtn.x = this.kaiGuangTf.x + this.kaiGuangTf.width + 20;
         this.kaiGuangBtn.y = 175;
         _loc3_.addChild(this.kaiGuangBtn);
         this.kaiGuangBtn.addEventListener(MouseEvent.CLICK,this.kaiGuangHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         UIConfig.isEnableDrag = true;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         this.kaiGuangBtn.removeEventListener(MouseEvent.CLICK,this.kaiGuangHandler);
         super.onCloseBtnClick(param1);
      }
      
      private function validateItem() : void
      {
         var _loc1_:int = 1;
         var _loc2_:int = this.lqManager.kaiGuangNeedInfo.kgChuiId;
         if(_loc1_ <= 0)
         {
            return;
         }
         var _loc3_:int = int(API.dataCenter.isBagExistItem(_loc2_));
         this.kgChuiCell.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc1_)
         {
            this.kgChuiCell.applyGrayFilter();
         }
         else
         {
            this.kgChuiCell.applyGrayFilter(false);
         }
         var _loc4_:int = this.lqManager.kaiGuangNeedInfo.kgShiCnt;
         var _loc5_:int = this.lqManager.kaiGuangNeedInfo.kgShiId;
         if(_loc4_ <= 0)
         {
            return;
         }
         _loc3_ = int(API.dataCenter.isBagExistItem(_loc5_));
         this.kgShiCell.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc4_)
         {
            this.kgShiCell.applyGrayFilter();
         }
         else
         {
            this.kgShiCell.applyGrayFilter(false);
         }
      }
      
      public function setData(param1:Object) : void
      {
         if(param1)
         {
            UIConfig.isEnableDrag = false;
            this.lqManager._itemId = param1.itemId;
            this.lqManager._itemPos = param1.position;
         }
      }
      
      public function showInfo() : void
      {
         var _loc1_:int = this.lqManager.kaiGuangNeedInfo.kgChuiId;
         var _loc2_:int = this.lqManager.kaiGuangNeedInfo.kgShiId;
         this.kgChuiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc1_);
         this.kgChuiCell.label.text = StringTool.getItemString(_loc1_);
         this.kgShiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc2_);
         this.kgShiCell.label.text = StringTool.getItemString(_loc2_);
         var _loc3_:int = this.lqManager.kaiGuangNeedInfo.kgShiCnt;
         var _loc4_:int = this.lqManager.kaiGuangNeedInfo.kgAtk;
         var _loc5_:int = this.lqManager.kaiGuangNeedInfo.kgMxHp;
         var _loc6_:int = this.lqManager.shiJieSkill;
         var _loc7_:int = this.lqManager.zhiyeSkill;
         this.kaiGuangTf.htmlText = CN.replaceString(LangUtil.get("KAIGUANG_WINDOW_Lable"),_loc4_,_loc5_,_loc6_,_loc7_,_loc3_);
      }
      
      private function kaiGuangHandler(param1:MouseEvent) : void
      {
         if(this.lqManager._itemId > 0 && this.lqManager._itemPos > 0)
         {
            this.kaiGuangBtn.enabled = false;
            API.client.requestLingEquipKaiGuang(this.lqManager._itemId,this.lqManager._itemPos);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.showInfo();
         this.validateItem();
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("KAIGUANG_WINDOW_TITLE");
         _contentBg.width = 505;
         _contentBg.height = 300;
         this.initUI();
      }
   }
}

