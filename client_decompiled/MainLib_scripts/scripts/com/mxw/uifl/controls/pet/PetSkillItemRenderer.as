package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.skill.SkillCell;
   import com.mxw.uifl.events.UIMainEvent;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class PetSkillItemRenderer extends Sprite implements ICellRenderer
   {
      
      public static const SELECTED_SKILL:String = "selectedSkill";
      
      private var _selectedBtn:MButton3;
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      private var _textField:TextArea2;
      
      private var _line:DisplayObject;
      
      private var _icon:SkillCell;
      
      private var _selected:Boolean;
      
      public function PetSkillItemRenderer()
      {
         super();
         this.createView();
      }
      
      private function createView() : void
      {
         this._icon = new SkillCellF();
         this._icon.x = 13;
         this._icon.y = 8;
         this._icon.setFloorTextVisible(false);
         addChild(this._icon);
         this._textField = new TextArea2();
         this._textField.paddingH = this._textField.paddingV = 0;
         this._textField.hasGlow = true;
         this._textField.setSize(290,50);
         this._textField.leading = 2;
         this._textField.x = 68;
         this._textField.y = 4;
         addChild(this._textField);
         this._selectedBtn = new MButtonF();
         this._selectedBtn.width = UIConfig.btn_width_two;
         this._selectedBtn.text = CN.PEISKILLITEMRENDERER_XUAN_ZHE;
         this._selectedBtn.x = this._textField.x + 295;
         this._selectedBtn.y = (57 - this._selectedBtn.height) / 2;
         addChild(this._selectedBtn);
         this._selectedBtn.addEventListener(MouseEvent.CLICK,this.clickHandler,false,0,true);
         this._line = new LineHPicF();
         this._line.width = 408;
         this._line.y = 57;
         addChild(this._line);
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
         var _loc2_:SkillInfo = new SkillInfo();
         _loc2_.id = this._data.skillId;
         var _loc3_:Object = API.dataCenter.createPetSkillObject(_loc2_.id,_loc2_.skillLevel);
         _loc3_.isStudied = false;
         this._icon.setCellPetValue(_loc3_);
         _loc3_ = ImgUtil.getImg(ImgType.String_,"PetSkill");
         var _loc4_:Object = _loc3_[this._data.skillId];
         var _loc5_:String = "<font color=\'#1e90ff\'>" + _loc4_.name + " </font><font color=\'#ffffff\'> " + (SkillDataTool.getPetSkillType(this._data.skillId) == 0 ? CN.PEISKILLITEMRENDERER_ZHU_DONG_SKILL : CN.PEISKILLITEMRENDERER_BEI_DONG_SKILL) + " </font><font color=\'#00ff00\'> " + (SkillDataTool.isAttackPetSkill(this._data.skillId) ? CN.PEISKILLITEMRENDERER_TUIJIAN_ATTACK_PET_STUDY : CN.PEISKILLITEMRENDERER_TUIJIAN_FUSHEN_PET_STUDY) + " <br/></font><font color=\'#ffffff\'>" + _loc4_.desc + "</font>";
         this._textField.htmlText = _loc5_;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         var _loc2_:UIMainEvent = new UIMainEvent(SELECTED_SKILL,true);
         _loc2_.data = this._data;
         this.dispatchEvent(_loc2_);
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
      }
   }
}

