/* (c) 2020 Peter Varkoly - all rights reserved */
/* (c) 2018 EXTIS GmbH - all rights reserved */
package de.cranix.dao;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

@JsonIgnoreProperties(ignoreUnknown = true)
public class SupportRequest {
	public enum SUPPORT_TYPE {
		Error, FeatureRequest, Feedback, ProductOrder, OfferInq, SalesInq
	};

	private String email		= "";
	private String subject		= "";
	private String description	= "";
	private String regcode		= "";

	private String product		= "CRANIX";
	private String fullName		= "";
	/* Legacy name fields. Kept so not-yet-updated CRANIX servers, which still send
	 * firstname and lastname, can deliver the name. getFullName() falls back to these. */
	private String firstname	= "";
	private String lastname		= "";
	private String company		= "";
	private SUPPORT_TYPE supporttype = SUPPORT_TYPE.Error;

	private String regcodeValidUntil	= "";
	private String status			= "";
	private String requestDate              = "";
	private String ticketno			= "";
	private String ticketResponseInfo	= "";
	private String attachment	= "";
	private String attachmentName	= "";
	private Date created;
	private Long cranixUserId   = null;
	private List<Long> cranixDeviceIds = new ArrayList<Long>();
	private List<Long> cranixRoomIds   = new ArrayList<Long>();

	@Override
	public String toString() {
		try {
			return new ObjectMapper().writeValueAsString(this);
		} catch (Exception e) {
			return "{ \"ERROR\" : \"CAN NOT MAP THE OBJECT\" }";
		}
	}

	public SupportRequest() {
	}
	public String getTicketResponseInfo() {
		return ticketResponseInfo;
	}

	public void setTicketResponseInfo(String ticketResponseInfo) {
		this.ticketResponseInfo = ticketResponseInfo;
	}
	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getSubject() {
		return subject;
	}

	public void setSubject(String subject) {
		this.subject = subject;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getRegcode() {
		return regcode;
	}

	public void setRegcode(String regcode) {
		this.regcode = regcode;
	}

	public String getRegcodeValidUntil() {
		return regcodeValidUntil;
	}

	public void setRegcodeValidUntil(String regcodeValidUntil) {
		this.regcodeValidUntil = regcodeValidUntil;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getRequestDate() {
	        return requestDate;
	}

	public void setRequestDate(String requestDate) {
	        this.requestDate = requestDate;
	}

	public String getTicketno() {
		return ticketno;
	}

	public void setTicketno(String ticketno) {
		this.ticketno = ticketno;
	}

	public String getProduct() {
		return product;
	}

	public void setProduct(String product) {
		this.product = product;
	}

	public String getFullName() {
		if (fullName != null && !fullName.trim().isEmpty()) {
			return fullName;
		}
		StringBuilder sb = new StringBuilder();
		if (firstname != null && !firstname.trim().isEmpty()) {
			sb.append(firstname.trim());
		}
		if (lastname != null && !lastname.trim().isEmpty()) {
			if (sb.length() > 0) {
				sb.append(' ');
			}
			sb.append(lastname.trim());
		}
		return sb.toString();
	}

	public void setFullName(String fullName) {
		this.fullName = fullName;
	}

	/**
	 * @deprecated Kept for compatibility with not-yet-updated CRANIX servers.
	 *             Use {@link #getFullName()} instead.
	 */
	@Deprecated
	public String getFirstname() {
		return firstname;
	}

	/**
	 * @deprecated Kept for compatibility with not-yet-updated CRANIX servers.
	 */
	@Deprecated
	public void setFirstname(String firstname) {
		this.firstname = firstname;
	}

	/**
	 * @deprecated Kept for compatibility with not-yet-updated CRANIX servers.
	 *             Use {@link #getFullName()} instead.
	 */
	@Deprecated
	public String getLastname() {
		return lastname;
	}

	/**
	 * @deprecated Kept for compatibility with not-yet-updated CRANIX servers.
	 */
	@Deprecated
	public void setLastname(String lastname) {
		this.lastname = lastname;
	}

	public String getCompany() {
		return company;
	}

	public void setCompany(String company) {
		this.company = company;
	}

	public SUPPORT_TYPE getSupporttype() {
		return supporttype;
	}

	public void setSupporttype(SUPPORT_TYPE supporttype) {
		this.supporttype = supporttype;
	}

	public String getAttachment() {
		return attachment;
	}

	public void setAttachment(String attachment) {
		this.attachment = attachment;
	}

	public String getAttachmentName() {
		return attachmentName;
	}

	public void setAttachmentName(String attachmentName) {
		this.attachmentName = attachmentName;
	}

	public Date getCreated() {
		return created;
	}

	public void setCreated(Date created) {
		this.created = created;
	}

	public Long getCranixUserId() {
		return cranixUserId;
	}

	public void setCranixUserId(Long cranixUserId) {
		this.cranixUserId = cranixUserId;
	}

	public List<Long> getCranixDeviceIds() {
		return cranixDeviceIds;
	}

	public void setCranixDeviceIds(List<Long> cranixDeviceIds) {
		this.cranixDeviceIds = cranixDeviceIds;
	}

	public List<Long> getCranixRoomIds() {
		return cranixRoomIds;
	}

	public void setCranixRoomIds(List<Long> cranixRoomIds) {
		this.cranixRoomIds = cranixRoomIds;
	}
}
