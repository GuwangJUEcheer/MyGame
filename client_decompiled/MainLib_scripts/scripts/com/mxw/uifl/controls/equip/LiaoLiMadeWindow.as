package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class LiaoLiMadeWindow extends UIWindow
   {
      
      private var _resultData:ItemData;
      
      private var _madeBtn:MButton3;
      
      private var _arrow:DisplayObject;
      
      private var _xiaoHaoField:FormItem2;
      
      private var _dropBtn:MButton3;
      
      private var _configInfo:Object;
      
      private var _descField:TextArea2;
      
      private var _itemData1:ItemData;
      
      private var _itemData2:ItemData;
      
      private var _caiLiaoCell1:SimpleItemCell;
      
      private var _caiLiaoCell2:SimpleItemCell;
      
      private var _label:MLabel;
      
      private var _resultCell:SimpleItemCell;
      
      public function LiaoLiMadeWindow()
      {
         super(241,319,true);
      }
      
      public function zhiZuoLiaoLi() : void
      {
         API.client.requestBuffHeCheng_makeBuff({
            "item0":this._itemData1.position,
            "item1":this._itemData2.position
         });
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         this.hideCursor();
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if(ItemType.isItemALiaoLiCaiLiao(param1.id))
            {
               if(!this._itemData1)
               {
                  this.setCaiLiao1Data(param1);
                  this.hideCursor();
                  return true;
               }
               if(!this._itemData2)
               {
                  if(this.isSameCaiLiao(param1,this._itemData1))
                  {
                     MDialog.showMessageDialog(LangUtil.get("LIAOLIMADEWINDOW_SAME_CAI_LIAO"),stage);
                     return false;
                  }
                  this.setCaiLiao2Data(param1);
                  this.hideCursor();
                  return true;
               }
            }
            else
            {
               MDialog.showMessageDialog(LangUtil.get("LIAOLIMADEWINDOW_NOT_CAI_LIAO"),stage);
            }
         }
         return false;
      }
      
      private function updateCaiLiao() : void
      {
         var _loc1_:int = 0;
         if(this._itemData1)
         {
            _loc1_ = int(API.dataCenter.isBagExistItem(this._itemData1.id));
            if(_loc1_ > 0)
            {
               this._caiLiaoCell1.label = _loc1_ + "";
            }
            else
            {
               this._caiLiaoCell1.itemData = null;
               this._itemData1 = null;
            }
         }
         else
         {
            this._caiLiaoCell1.itemData = null;
         }
         if(this._itemData2)
         {
            _loc1_ = int(API.dataCenter.isBagExistItem(this._itemData2.id));
            if(_loc1_ > 0)
            {
               this._caiLiaoCell2.label = _loc1_ + "";
            }
            else
            {
               this._caiLiaoCell2.itemData = null;
               this._itemData2 = null;
            }
         }
         else
         {
            this._caiLiaoCell2.itemData = null;
         }
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         if(param1)
         {
            if(ItemType.isItemALiaoLiCaiLiao(param1.id))
            {
               if(param2 == this._caiLiaoCell1)
               {
                  if(this.isSameCaiLiao(param1,this._itemData2))
                  {
                     MDialog.showMessageDialog(LangUtil.get("LIAOLIMADEWINDOW_SAME_CAI_LIAO"),stage);
                     return;
                  }
                  this.setCaiLiao1Data(param1);
               }
               else
               {
                  if(this.isSameCaiLiao(param1,this._itemData1))
                  {
                     MDialog.showMessageDialog(LangUtil.get("LIAOLIMADEWINDOW_SAME_CAI_LIAO"),stage);
                     return;
                  }
                  this.setCaiLiao2Data(param1);
               }
            }
            else
            {
               MDialog.showMessageDialog(LangUtil.get("LIAOLIMADEWINDOW_NOT_CAI_LIAO"),stage);
            }
         }
      }
      
      private function isSameCaiLiao(param1:ItemData, param2:ItemData) : Boolean
      {
         if(Boolean(param2) && Boolean(param1))
         {
            return param1.id == param2.id;
         }
         return false;
      }
      
      public function onBuffHeCheng_updateStatus(param1:Object) : void
      {
         var _loc2_:ItemData = null;
         if(param1.buffItemId == 0)
         {
            API.ui.addNotice(LangUtil.get("LIAOLIMADEWINDOW_ZHI_ZUO_FAIL"));
         }
         else
         {
            API.ui.addNotice(LangUtil.get("LIAOLIMADEWINDOW_ZHI_ZUO_SUCCESS"));
            _loc2_ = ItemFactory.createSingleItem(param1.buffItemId);
            this.setResultData(_loc2_);
            this._dropBtn.text = LangUtil.get("LIAOLIMADEWINDOW_PICK_UP_BUTTON_NAME");
         }
         this.updateCaiLiao();
         this._xiaoHaoField.contentText = BaseUtil.getConditionString(this._configInfo.money,API.dataCenter.cocoNuts,"#ffffff");
      }
      
      private function pickItemOut() : void
      {
         this._resultCell.itemData = null;
         this._resultData = null;
         this._dropBtn.text = LangUtil.get("LIAOLIMADEWINDOW_DROP_BUTTON_NAME");
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         if(this._dropBtn.text == LangUtil.get("LIAOLIMADEWINDOW_DROP_BUTTON_NAME"))
         {
            if(Boolean(this._itemData1) && Boolean(this._itemData2))
            {
               API.ui.addNotice(LangUtil.get("LIAOLIMADEWINDOW_CAI_LIAO_READY"));
               return;
            }
            CursorManager.getInstance().showCursorUI("UpShelfCursor");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.validateItem;
         }
         else
         {
            this.pickItemOut();
         }
      }
      
      private function setCaiLiao1Data(param1:ItemData) : void
      {
         this._caiLiaoCell1.itemData = param1;
         this._itemData1 = param1;
         this.updateCaiLiao();
      }
      
      private function setConfigure() : void
      {
         this._configInfo = new Object();
         var _loc1_:Object = ImgUtil.getImg(ImgType.BuffHeCheng,"info");
         this._configInfo.money = _loc1_.money;
      }
      
      private function itemDataChanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._itemData1)
         {
            _loc2_ = this._itemData1.position;
            _loc3_ = this._itemData1.id;
            this._itemData1 = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0));
            if(!this._itemData1 || this._itemData1.id != _loc3_)
            {
               this._itemData1 = null;
            }
         }
         if(this._itemData2)
         {
            _loc2_ = this._itemData2.position;
            _loc3_ = this._itemData2.id;
            this._itemData2 = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0));
            if(!this._itemData2 || this._itemData2.id != _loc3_)
            {
               this._itemData2 = null;
            }
         }
         this.updateCaiLiao();
      }
      
      private function zhiZhuoHandler(param1:MouseEvent) : void
      {
         if(this._resultData)
         {
            this.pickItemOut();
         }
         if(!this._itemData1 || !this._itemData2)
         {
            API.ui.addNotice(LangUtil.get("LIAOLIMADEWINDOW_NO_CAI_LIAO"));
            return;
         }
         if(this._configInfo.money > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         EquipManager.getInstance().showLoadingBar(LangUtil.get("LIAOLIMADEWINDOW_ZHI_ZUO_LIAO_LI"),this.zhiZuoLiaoLi);
      }
      
      private function setCaiLiao2Data(param1:ItemData) : void
      {
         this._caiLiaoCell2.itemData = param1;
         this._itemData2 = param1;
         this.updateCaiLiao();
      }
      
      private function setResultData(param1:ItemData) : void
      {
         this._resultCell.itemData = param1;
         this._resultCell.label = "1";
         this._resultData = param1;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("LIAOLIMADEWINDOW_TITLE");
         this._descField = new TextArea2();
         this._descField.setPosition(_contentBg.x + UIConfig.CONTENT_GAP,_contentBg.y + UIConfig.CONTENT_GAP);
         this._descField.setSize(_contentBg.width - UIConfig.CONTENT_GAP * 2,56);
         this._descField.htmlText = LangUtil.get("LIAOLIMADEWINDOW_DESC");
         addChild(this._descField);
         var _loc1_:DisplayObject = new MPane_background();
         _loc1_.width = this._descField.width;
         _loc1_.height = 162;
         _loc1_.x = this._descField.x;
         _loc1_.y = this._descField.y + this._descField.height;
         addChild(_loc1_);
         this._label = BaseUtil.getLabel(LangUtil.get("LIAOLIMADEWINDOW_LABEL"),UIConfig.UI_ORANGE);
         this._label.setPosition(_loc1_.x,_loc1_.y + 2);
         this._label.adjustContent = false;
         this._label.align = "center";
         this._label.width = _loc1_.width;
         addChild(this._label);
         this._dropBtn = BaseUtil.getButton(LangUtil.get("LIAOLIMADEWINDOW_DROP_BUTTON_NAME"));
         this._dropBtn.isScale9Grid = false;
         this._dropBtn.width = UIConfig.btn_width_four;
         this._dropBtn.x = (_width - this._dropBtn.width) / 2;
         this._dropBtn.y = this._label.y + 24;
         addChild(this._dropBtn);
         this._dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._caiLiaoCell1 = new SimpleItemCell();
         this._caiLiaoCell1.y = this._dropBtn.y + this._dropBtn.height + UIConfig.BORDER_GAP;
         this._caiLiaoCell1.x = 59;
         this._caiLiaoCell1.dropItemFun = this.dropItemHandler;
         addChild(this._caiLiaoCell1);
         this._caiLiaoCell2 = new SimpleItemCell();
         this._caiLiaoCell2.y = this._caiLiaoCell1.y;
         this._caiLiaoCell2.x = _width - this._caiLiaoCell2.width - 59;
         this._caiLiaoCell2.dropItemFun = this.dropItemHandler;
         addChild(this._caiLiaoCell2);
         this._arrow = new UISwfMovieClipAgent("UISwf_LiaoLi_Arrow",true).mcIgnoreLoading;
         this._arrow.y = this._caiLiaoCell1.y + this._caiLiaoCell1.height - 22;
         this._arrow.x = (_width - 44) / 2;
         addChild(this._arrow);
         this._resultCell = new SimpleItemCell();
         this._resultCell.y = this._arrow.y + 46;
         this._resultCell.x = (_width - this._resultCell.width) / 2;
         this._resultCell.height = 40;
         addChild(this._resultCell);
         this._xiaoHaoField = BaseUtil.getFormItem(LangUtil.get("LIAOLIMADEWINDOW_NEED_MONEY"),[UIConfig.UI_ORANGE,16777215],[64,80],true);
         this._xiaoHaoField.x = (_width - this._xiaoHaoField.width) / 2;
         this._xiaoHaoField.y = _loc1_.y + _loc1_.height + 1;
         addChild(this._xiaoHaoField);
         this._madeBtn = BaseUtil.getButton(LangUtil.get("LIAOLIMADEWINDOW_ZHIZUO_BUTTON_NAME"));
         this._madeBtn.isScale9Grid = false;
         this._madeBtn.width = UIConfig.btn_width_two;
         this._madeBtn.x = (_width - this._madeBtn.width) / 2;
         this._madeBtn.y = _height - this._madeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._madeBtn);
         this._madeBtn.addEventListener(MouseEvent.CLICK,this.zhiZhuoHandler,false,0,true);
         this.setConfigure();
         this._xiaoHaoField.contentText = BaseUtil.getConditionString(this._configInfo.money,API.dataCenter.cocoNuts,"#ffffff");
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChanged);
      }
      
      private function hideCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
      }
   }
}

