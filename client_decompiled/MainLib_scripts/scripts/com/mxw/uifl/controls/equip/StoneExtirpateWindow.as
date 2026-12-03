package com.mxw.uifl.controls.equip
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.DisplayObject;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class StoneExtirpateWindow extends MUIComponent implements IEquipWindow
   {
      
      private var _descTextField:EquipLineTextArea;
      
      private var _textField:TextArea2;
      
      private var _label:TextArea2;
      
      private var _helpImage:DisplayObject;
      
      public function StoneExtirpateWindow()
      {
         super();
      }
      
      public function updateView() : void
      {
      }
      
      public function submitToHandle() : void
      {
      }
      
      public function showView() : void
      {
      }
      
      public function backItemToEquip() : void
      {
      }
      
      public function operationResultHandler(param1:Object) : void
      {
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         return false;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._helpImage = new UISwfMovieClipAgent("UISwf_Stone_StoneInlayHelp",true).mcIgnoreLoading;
         this._helpImage.x = UIConfig.CONTENT_GAP;
         this._helpImage.y = UIConfig.CONTENT_GAP;
         addChild(this._helpImage);
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setPosition(this._helpImage.x + 131,UIConfig.CONTENT_GAP);
         this._descTextField.width = 178;
         this._descTextField.setSize(178,140);
         this._descTextField.setText(CN.EQUIP_STONE_EXTIRPATE_DESCS[0]);
         addChild(this._descTextField);
         this._label = new TextArea2();
         this._label.hasGlow = true;
         this._label.setPosition(UIConfig.CONTENT_GAP,this._helpImage.y + 166);
         this._label.setSize(307,40);
         this._label.htmlText = CN.EQUIP_STONE_EXTIRPATE_DESCS[1];
         addChild(this._label);
         this._textField = new TextArea2();
         this._textField.paddingH = this._textField.paddingV = 4;
         this._textField.hasGlow = true;
         this._textField.setSize(306,88);
         this._textField.setPosition(UIConfig.CONTENT_GAP,this._label.y + this._label.height - 2);
         this._textField.setSkin(MPane_background);
         var _loc1_:TextFormat = this._textField.textFormat;
         _loc1_.color = 65280;
         this._textField.textFormat = _loc1_;
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._textField.htmlText = CN.EQUIP_STONE_EXTIRPATE_DESCS[2];
         addChild(this._textField);
      }
   }
}

