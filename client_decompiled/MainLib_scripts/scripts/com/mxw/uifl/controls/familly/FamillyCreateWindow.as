package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.banghui.BanghuiCreateInfo;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   public class FamillyCreateWindow extends UIWindow
   {
      
      private var _createBtn:MButton3;
      
      private var _tiaoJianTextArea:MLabel;
      
      private var _flagList:Array;
      
      private var _nameForm:FormItem2;
      
      private var _qiNameInput:MTextInput2;
      
      private var _qiShuoMingSkin:LeafBorder;
      
      private var _zhuShuCell:ItemCaiLiaoBox;
      
      private var _qiTiaoJianSkin:LeafBorder;
      
      private var _descLabel:MGlowLabel;
      
      private var _isChecked:Boolean = false;
      
      private var _descTextArea:TextArea2;
      
      private var _pageComponent:PageComponent;
      
      private var _qiItem:SimpleItemCell;
      
      private var _qiSelectionSkin:LeafBorder;
      
      private var _nameValidateBtn:MButton3;
      
      private var _shuoMingTextArea:TextArea2;
      
      public function FamillyCreateWindow()
      {
         super(461,394,true);
      }
      
      private function inputFocusOutHander(param1:FocusEvent) : void
      {
         var _loc2_:TextField = param1.currentTarget as TextField;
         if(_loc2_ == this._nameForm.contentField.textField && this._nameForm.contentField.text == "")
         {
            _loc2_.text = CN.NAME_PROMPT;
         }
         else if(_loc2_ == this._descTextArea.textField && this._descTextArea.textField.text == "")
         {
            _loc2_.text = CN.GONGGAO_PROMPT;
         }
         else if(_loc2_ == this._qiNameInput.textField && this._qiNameInput.textField.text == "")
         {
            _loc2_.text = CN.JIAHUI_NAME_PROMPT;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChanged);
      }
      
      public function initView() : void
      {
         var _loc1_:Object = null;
         var _loc2_:String = null;
         this._nameForm.contentField.text = CN.NAME_PROMPT;
         this._qiNameInput.text = CN.JIAHUI_NAME_PROMPT;
         this._descTextArea.text = CN.GONGGAO_PROMPT;
         if(!this._flagList)
         {
            this._flagList = new Array();
            _loc1_ = ImgUtil.getImg(ImgType.BangHui,"flagStyle");
            for(_loc2_ in _loc1_)
            {
               if(_loc2_.charAt(0) == "1" && _loc2_.length < 5)
               {
                  this._flagList.push(_loc2_);
               }
            }
         }
         this._pageComponent.reset(this._flagList.length,1);
         this.updatePageHanlder(null);
      }
      
      private function nameValidateHandler(param1:MouseEvent) : void
      {
         if(!this.validateInput())
         {
            return;
         }
         API.client.requestBanghuiCheckBanghuiName(this._nameForm.contentField.text);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:MGlowLabel = null;
         var _loc3_:DisplayObject = null;
         super.createChildren();
         title = CN.FAMILLY_CREATE_WINDOW_TITLE;
         this._nameForm = new FormItem2();
         this._nameForm.contentField.enableInput = true;
         this._nameForm.titleColor = UIConfig.UI_ORANGE;
         this._nameForm.contentColor = 16777215;
         this._nameForm.contentField.align = "left";
         this._nameForm.setTitleAndContentSize(86,266);
         this._nameForm.title = CN.FAMILLY_CREATE_INPUT_FAMILLY_NAME;
         this._nameForm.x = _contentBg.x + 10;
         this._nameForm.y = _contentBg.y + 8;
         addChild(this._nameForm);
         this._nameForm.contentField.textField.addEventListener(FocusEvent.FOCUS_IN,this.inputFocusInHander,false,0,true);
         this._nameForm.contentField.textField.addEventListener(FocusEvent.FOCUS_OUT,this.inputFocusOutHander,false,0,true);
         this._nameForm.contentField.textField.maxChars = 6;
         this._nameForm.contentField.textField.restrict = "^ 　";
         this._nameValidateBtn = new MButtonF();
         this._nameValidateBtn.width = UIConfig.btn_width_four;
         this._nameValidateBtn.text = CN.FAMILLY_CREATE_NAME_VALIDATE_BTN;
         addChild(this._nameValidateBtn);
         this._nameValidateBtn.x = this._nameForm.x + this._nameForm.width + UIConfig.BORDER_GAP;
         this._nameValidateBtn.y = this._nameForm.y;
         this._nameValidateBtn.addEventListener(MouseEvent.CLICK,this.nameValidateHandler,false,0,true);
         this._descLabel = new MGlowLabel();
         this._descLabel.color = UIConfig.UI_ORANGE;
         this._descLabel.text = CN.FAMILLY_CREATE_INPUT_FAMILLY_NOTICE;
         this._descLabel.setPosition(this._nameForm.x,this._nameForm.y + this._nameForm.height - 3);
         addChild(this._descLabel);
         this._descTextArea = new TextArea2();
         this._descTextArea.paddingLeft = this._descTextArea.paddingRight = 4;
         this._descTextArea.paddingTop = this._descTextArea.paddingBottom = 4;
         this._descTextArea.setSize(_contentBg.width - 20,107);
         this._descTextArea.hasGlow = true;
         this._descTextArea.type = TextFieldType.INPUT;
         this._descTextArea.leading = 2;
         this._descTextArea.setPosition(this._nameForm.x,this._descLabel.y + 23);
         this._descTextArea.setSkin(MTextInput_background);
         addChild(this._descTextArea);
         this._descTextArea.textField.addEventListener(FocusEvent.FOCUS_IN,this.inputFocusInHander,false,0,true);
         this._descTextArea.textField.addEventListener(FocusEvent.FOCUS_OUT,this.inputFocusOutHander,false,0,true);
         this._descTextArea.textField.maxChars = 200;
         this._qiShuoMingSkin = new LeafBorder(20);
         this._qiShuoMingSkin.setSize(171,141);
         this._qiShuoMingSkin.setPosition(_contentBg.x + UIConfig.BORDER_GAP,this._descTextArea.y + this._descTextArea.height + 20);
         addChild(this._qiShuoMingSkin);
         this._qiShuoMingSkin.labelText = LangUtilUI.get("UI_69");
         this._qiSelectionSkin = new LeafBorder(13);
         this._qiSelectionSkin.setSize(131,this._qiShuoMingSkin.height);
         this._qiSelectionSkin.setPosition(this._qiShuoMingSkin.x + this._qiShuoMingSkin.width + 1,this._qiShuoMingSkin.y);
         addChild(this._qiSelectionSkin);
         this._qiSelectionSkin.labelText = LangUtilUI.get("UI_61");
         this._qiTiaoJianSkin = new LeafBorder(13);
         this._qiTiaoJianSkin.setSize(131,this._qiShuoMingSkin.height);
         this._qiTiaoJianSkin.setPosition(this._qiSelectionSkin.x + this._qiSelectionSkin.width + 1,this._qiShuoMingSkin.y);
         addChild(this._qiTiaoJianSkin);
         this._qiTiaoJianSkin.labelText = LangUtilUI.get("UI_14");
         _loc1_ = new MGlowLabel();
         _loc1_.width = 150;
         _loc1_.adjustContent = false;
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.text = CN.FAMILLY_CREATE_INPUT_FAMILLY_EMBLEM;
         _loc1_.setPosition(this._qiShuoMingSkin.x + 15,this._qiShuoMingSkin.y + 10);
         addChild(_loc1_);
         this._qiNameInput = new MTextInput2();
         this._qiNameInput.enableInput = true;
         this._qiNameInput.textField.maxChars = 6;
         this._qiNameInput.setPosition(_loc1_.x,_loc1_.y + 24);
         addChild(this._qiNameInput);
         this._qiNameInput.textField.addEventListener(FocusEvent.FOCUS_IN,this.inputFocusInHander,false,0,true);
         this._qiNameInput.textField.addEventListener(FocusEvent.FOCUS_OUT,this.inputFocusOutHander,false,0,true);
         var _loc2_:DisplayObject = new LineHPicF();
         _loc2_.width = this._qiShuoMingSkin.width - UIConfig.BORDER_GAP * 2;
         _loc2_.x = this._qiShuoMingSkin.x + UIConfig.BORDER_GAP;
         _loc2_.y = this._qiNameInput.y + this._qiNameInput.height + 4;
         addChild(_loc2_);
         this._shuoMingTextArea = new TextArea2();
         this._shuoMingTextArea.hasGlow = true;
         this._shuoMingTextArea.leading = 2;
         this._shuoMingTextArea.setPosition(_loc1_.x,_loc2_.y + 4);
         this._shuoMingTextArea.setSize(this._qiShuoMingSkin.width - this._shuoMingTextArea.x - 6,73);
         addChild(this._shuoMingTextArea);
         this._shuoMingTextArea.text = CN.FAMILLY_CREATE_EMBLEM_SHUOYMING;
         this._qiItem = new SimpleItemCell();
         this._qiItem.x = this._qiSelectionSkin.x + (this._qiSelectionSkin.width - this._qiItem.width) / 2;
         this._qiItem.y = this._qiSelectionSkin.y + 40;
         addChild(this._qiItem);
         _loc3_ = new LineHPicF();
         _loc3_.width = this._qiSelectionSkin.width - UIConfig.BORDER_GAP * 2;
         _loc3_.x = this._qiSelectionSkin.x + UIConfig.BORDER_GAP;
         _loc3_.y = this._qiItem.y + this._qiItem.height + 12;
         addChild(_loc3_);
         this._pageComponent = new PageComponent(0);
         this._pageComponent.x = this._qiSelectionSkin.x + (this._qiSelectionSkin.width - this._pageComponent.width) / 2;
         this._pageComponent.y = _loc3_.y + 12;
         addChild(this._pageComponent);
         this._pageComponent.firstAndLastBtnVisible = false;
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.updatePageHanlder,false,0,true);
         this._tiaoJianTextArea = new MGlowLabel();
         this._tiaoJianTextArea.adjustContent = false;
         this._tiaoJianTextArea.color = UIConfig.UI_GREEN;
         this._tiaoJianTextArea.align = "center";
         this._tiaoJianTextArea.setSize(this._qiTiaoJianSkin.width - 4,20);
         this._tiaoJianTextArea.setPosition(this._qiTiaoJianSkin.x,_loc1_.y);
         addChild(this._tiaoJianTextArea);
         this._tiaoJianTextArea.text = CN.FAMILLY_CREATE_TIAOJIAN;
         this._zhuShuCell = new ItemCaiLiaoBox(true);
         this._zhuShuCell.itemCell.itemData = ItemFactory.createSingleItem(FamillyManager.getInstance().getFamillyCreateCfg().item[0].id);
         this._zhuShuCell.itemCell.label = "1";
         this._zhuShuCell.setPosition(this._qiTiaoJianSkin.x + (this._qiTiaoJianSkin.width - 40) / 2,this._qiTiaoJianSkin.y + 40);
         addChild(this._zhuShuCell);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChanged);
         this._createBtn = new MButtonF();
         this._createBtn.width = UIConfig.btn_width_two;
         this._createBtn.text = CN.FAMILLY_CREATE;
         addChild(this._createBtn);
         this._createBtn.x = _width - this._createBtn.width - UIConfig.CONTENT_GAP;
         this._createBtn.y = _height - this._createBtn.height - UIConfig.BORDER_GAP;
         this._createBtn.addEventListener(MouseEvent.CLICK,this.creatJiaZhuHandler,false,0,true);
         this.itemDataChanged(null);
      }
      
      private function itemDataChanged(param1:Event) : void
      {
         this._zhuShuCell.hasItem();
      }
      
      private function updatePageHanlder(param1:PageEvent) : void
      {
         var _loc2_:int = this._pageComponent.currentPage - 1;
         var _loc3_:int = int(this._flagList[_loc2_]);
         this._qiItem.setIcon(PicTool.getJiaHuiPic(_loc3_));
      }
      
      private function validateInput() : Boolean
      {
         if(this._nameForm.contentField.text == "" || this._nameForm.contentField.text == CN.NAME_PROMPT)
         {
            MDialog.showMessageDialog(CN.FAMILLY_CREATE_NAME_TIP,stage);
            return false;
         }
         if(this._nameForm.contentField.text.length < 2)
         {
            MDialog.showMessageDialog(CN.FAMILLY_CREATE_NAME_LENGTH_TIP,stage);
            return false;
         }
         return true;
      }
      
      private function inputFocusInHander(param1:FocusEvent) : void
      {
         var _loc2_:TextField = param1.currentTarget as TextField;
         if(_loc2_ == this._nameForm.contentField.textField && this._nameForm.contentField.text == CN.NAME_PROMPT)
         {
            _loc2_.text = "";
         }
         else if(_loc2_ == this._descTextArea.textField && this._descTextArea.textField.text == CN.GONGGAO_PROMPT)
         {
            _loc2_.text = "";
         }
         else if(_loc2_ == this._qiNameInput.textField && this._qiNameInput.textField.text == CN.JIAHUI_NAME_PROMPT)
         {
            _loc2_.text = "";
         }
      }
      
      public function checkNameResult(param1:Boolean) : void
      {
         this._isChecked = param1;
      }
      
      private function creatJiaZhuHandler(param1:MouseEvent) : void
      {
         if(!this.validateInput())
         {
            return;
         }
         if(this._nameForm.contentField.text.length < 2)
         {
            MDialog.showMessageDialog(CN.FAMILLY_CREATE_NAME_LENGTH_TIP,stage);
            return;
         }
         if(this._qiNameInput.textField.text == "" || this._qiNameInput.textField.text == CN.JIAHUI_NAME_PROMPT)
         {
            MDialog.showMessageDialog(CN.FAMILLY_CREATE_EMBLEM_TIP,stage);
            return;
         }
         if(this._qiNameInput.textField.text.length < 2)
         {
            MDialog.showMessageDialog(CN.FAMILLY_CREATE_EMBLEM_LENGTH_TIP,stage);
            return;
         }
         var _loc2_:BanghuiCreateInfo = new BanghuiCreateInfo();
         _loc2_.name = this._nameForm.contentField.text;
         _loc2_.notice = this._descTextArea.textField.text == CN.GONGGAO_PROMPT ? "" : this._descTextArea.textField.text;
         _loc2_.flagName = this._qiNameInput.textField.text;
         _loc2_.flagStyle = int(this._flagList[this._pageComponent.currentPage - 1]);
         FamillyManager.getInstance().createFamilly(_loc2_);
      }
   }
}

