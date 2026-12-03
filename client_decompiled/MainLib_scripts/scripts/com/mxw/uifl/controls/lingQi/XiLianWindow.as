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
   
   public class XiLianWindow extends UIWindow
   {
      
      private var xiLianBtn:MButton3;
      
      private var lqManager:LingQiManager = LingQiManager.getInstance();
      
      private var xlShiCell:ItemCaiLiaoBox;
      
      private var xiLianTf:TextArea2;
      
      public function XiLianWindow()
      {
         super(520,345,true);
         this.lqManager.loadCfg();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         UIConfig.isEnableDrag = true;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         this.xiLianBtn.removeEventListener(MouseEvent.CLICK,this.xiLianHandler);
         super.onCloseBtnClick(param1);
      }
      
      public function showInfo() : void
      {
         var _loc1_:int = this.lqManager.xiLanNeedInfo.xlShiId;
         this.xlShiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc1_);
         this.xlShiCell.label.text = StringTool.getItemString(_loc1_);
         var _loc2_:int = int(API.dataCenter.isBagExistItem(_loc1_));
         this.xlShiCell.itemCell.label = _loc2_ + "";
         var _loc3_:int = this.lqManager.xiLanNeedInfo.xlShiCnt;
         var _loc4_:int = this.lqManager.plusAttr;
         this.xiLianTf.htmlText = CN.replaceString(LangUtil.get("XILIAN_WINDOW_Lable"),_loc4_,_loc3_);
      }
      
      public function setData(param1:Object) : void
      {
         if(param1)
         {
            UIConfig.isEnableDrag = false;
            this.lqManager._itemId = param1.itemId;
            this.lqManager._itemPos = param1.position;
            if(param1.hasOwnProperty("plusAttrList") && param1.plusAttrList.length > 0)
            {
               this.lqManager.updatePlusAttr(param1.plusAttrList);
               if(isDatReady())
               {
                  this.showInfo();
               }
            }
            else
            {
               this.lqManager.plusAttr = 0;
            }
         }
      }
      
      private function xiLianHandler(param1:MouseEvent) : void
      {
         if(this.lqManager._itemId > 0 && this.lqManager._itemPos > 0)
         {
            API.client.requestLingEquipWashUp(this.lqManager._itemId,this.lqManager._itemPos);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.showInfo();
         this.validateItem();
      }
      
      private function validateItem() : void
      {
         var _loc1_:int = this.lqManager.xiLanNeedInfo.xlShiCnt;
         var _loc2_:int = this.lqManager.xiLanNeedInfo.xlShiId;
         if(_loc1_ <= 0)
         {
            return;
         }
         var _loc3_:int = int(API.dataCenter.isBagExistItem(_loc2_));
         this.xlShiCell.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc1_)
         {
            this.xlShiCell.applyGrayFilter();
         }
         else
         {
            this.xlShiCell.applyGrayFilter(false);
         }
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("XILIAN_WINDOW_TITLE");
         _contentBg.width = 505;
         _contentBg.height = 300;
         this.initUI();
      }
      
      private function initUI() : void
      {
         var _loc3_:Sprite = null;
         var _loc1_:Sprite = new MPane_background();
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
         _loc2_.htmlText = LangUtil.get("XILIAN_WINDOW_DESC");
         _loc1_.addChild(_loc2_);
         _loc3_ = new MPane_background();
         _loc3_.width = _loc1_.width;
         _loc3_.height = 226;
         _loc3_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc1_.y + _loc1_.height + 1;
         addChild(_loc3_);
         this.xiLianTf = new TextArea2();
         this.xiLianTf.hasGlow = true;
         this.xiLianTf.leading = 4;
         this.xiLianTf.setSize(_loc3_.width - 150,_loc3_.height);
         this.xiLianTf.setPosition(UIConfig.BORDER_GAP,10);
         this.xiLianTf.htmlText = LangUtil.get("XILIAN_WINDOW_Lable");
         _loc3_.addChild(this.xiLianTf);
         this.xlShiCell = new ItemCaiLiaoBox(true);
         this.xlShiCell.setPosition(this.xiLianTf.x + this.xiLianTf.width,80);
         this.xlShiCell.width = 60;
         this.xlShiCell.label.text = "";
         _loc3_.addChild(this.xlShiCell);
         this.xiLianBtn = new MButtonF();
         this.xiLianBtn.width = UIConfig.btn_width_four;
         this.xiLianBtn.text = LangUtil.get("XILIAN_WINDOW_LINGHUA_BTN");
         this.xiLianBtn.x = this.xlShiCell.x;
         this.xiLianBtn.y = 175;
         _loc3_.addChild(this.xiLianBtn);
         this.xiLianBtn.addEventListener(MouseEvent.CLICK,this.xiLianHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
   }
}

